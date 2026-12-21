const fs = require("fs").promises;
const axios = require('axios');
const FormData = require('form-data');

// Models
const Recipe = require("../../models/Recipe");
const PantryItem = require("../../models/PantryItem");
const ProductCache = require("../../models/ProductCache");
const RecipeHistory = require("../../models/RecipeHistory");
const MasterIngredient = require("../../models/MasterIngredients");
const UserProfile = require("../../models/UserProfile");

// Utils & Schemas
const { generateStructuredContent, parseJsonResponse } = require("../../config/gemini");
const { assertAiQuotaAvailable, consumeAiQuota } = require("./quota.service");
const { escapeRegExp } = require("../../utils/textNormalize");
const {
    buildRestrictionList,
    filterSafeRecipes,
    formatProfilePromptContext,
} = require("../../utils/personalization");
const {
    barcodeSchema,
    imageScanSchema,
    recipeSuggestionSchema,
    getRecipeSuggestionSystemInstruction,
    getBarcodePrompt,
    getImageScanPrompt,
    getRecipeSuggestionPrompt
} = require("../../utils/scanPrompts");

// --- HELPER FUNCTIONS ---
const safeParseJSON = parseJsonResponse;

const parseNumber = (val) => {
    if (typeof val === 'number') return val;
    if (!val) return 0;
    const match = val.toString().match(/(\d+(\.\d+)?)/);
    return match ? parseFloat(match[0]) : 0;
};

const parseCookingTime = (timeStr) => {
    if (!timeStr) return 30;
    const str = timeStr.toString().toLowerCase();

    // Xử lý khoảng (15-20 phút)
    const rangeMatch = str.match(/(\d+)\s*-\s*(\d+)/);
    if (rangeMatch) return Math.round((parseInt(rangeMatch[1]) + parseInt(rangeMatch[2])) / 2);

    const match = str.match(/(\d+)/);
    return match ? parseInt(match[0]) : 30;
};

const mapStorageToVietnamese = (storageInput) => {
    if (!storageInput) return 'Ngăn mát';
    const s = storageInput.toString().toUpperCase().trim();
    if (s.includes('FREEZER') || s.includes('ĐÔNG')) return 'Ngăn đông';
    if (s.includes('PANTRY') || s.includes('BẾP') || s.includes('TỦ')) return 'Tủ bếp';
    return 'Ngăn mát';
};

const ScanService = {
    async processBarcodeScan(barcode, lang, userId = null) {
        const cachedProduct = await ProductCache.findOne({ barcode });
        if (cachedProduct) {
            return { ...cachedProduct.toObject(), found: true, is_food: true, source: "Cache" };
        }

        let aiData = null;
        let knownName = "";

        try {
            const apiResponse = await axios.get(
                `https://world.openfoodfacts.org/api/v0/product/${barcode}.json`,
                { timeout: 3000 }
            );
            const data = apiResponse.data;
            if (data.status === 1 && data.product) {
                const p = data.product;
                knownName = p.product_name_vi || p.product_name || "";
                aiData = {
                    found: true, is_food: true, name: knownName,
                    image_url: p.image_url || "", unit: "cái", source: "OpenFoodFacts"
                };
            }
        } catch (e) {
            console.log("OpenFoodFacts API bypassed/failed, falling back to Gemini...");
        }

        if (!aiData) {
            await assertAiQuotaAvailable(userId, lang);
            const prompt = getBarcodePrompt(barcode, knownName, lang);
            const text = await generateStructuredContent({
                contents: prompt,
                responseSchema: barcodeSchema,
                temperature: 0.2
            });
            aiData = safeParseJSON(text);
            if (aiData && typeof aiData === 'object') {
                await consumeAiQuota(userId, lang);
                aiData.source = "Gemini AI";
            }
        }

        if (aiData && aiData.found !== false) {
            ProductCache.updateOne({ barcode }, { $set: aiData }, { upsert: true }).catch(() => { });
        }
        return aiData;
    },

    async processImageScan(fileInput, mimeType, lang, userId = null) {
        // Hỗ trợ cả fileBuffer (từ memoryStorage) lẫn filePath (từ diskStorage)
        const fileBuffer = Buffer.isBuffer(fileInput) ? fileInput : await fs.readFile(fileInput);

        let detectedHints = [];

        // Gọi Roboflow (Nếu có config)
        if (process.env.ROBOFLOW_API_KEY && process.env.ROBOFLOW_MODEL_ID) {
            try {
                const formData = new FormData();
                formData.append("file", fileBuffer, {
                    filename: 'image.jpg',
                    contentType: mimeType
                });

                const roboflowUrl = `https://detect.roboflow.com/${process.env.ROBOFLOW_MODEL_ID}?api_key=${process.env.ROBOFLOW_API_KEY}&confidence=30`;

                const response = await axios.post(roboflowUrl, formData, {
                    headers: { ...formData.getHeaders() },
                    timeout: 5000
                });
                detectedHints = [...new Set((response.data.predictions || []).map(p => p.class))];
            } catch (err) {
                console.warn("⚠️ Roboflow failed/skipped:", err.message);
            }
        }

        console.log("🧠 Sending Image to Gemini Structured Model...");
        try {
            await assertAiQuotaAvailable(userId, lang);
            const imageBase64 = fileBuffer.toString("base64");
            const prompt = getImageScanPrompt(detectedHints, lang);

            const text = await generateStructuredContent({
                contents: [
                    prompt,
                    { inlineData: { data: imageBase64, mimeType: mimeType } }
                ],
                responseSchema: imageScanSchema,
                temperature: 0.2
            });

            const ingredients = safeParseJSON(text);
            if (!ingredients || !Array.isArray(ingredients)) {
                throw new Error("AI response format invalid");
            }
            await consumeAiQuota(userId, lang);
            return ingredients;

        } catch (error) {
            if (error.code === 'AI_QUOTA_EXCEEDED' || error.statusCode === 402) throw error;
            console.error("❌ Gemini Scan Error:", error.message);
            throw new Error("Không thể phân tích hình ảnh lúc này. Vui lòng thử lại.");
        }
    },

    async addToPantry(userId, itemData) {
        let { name, quantity, weight, unit, image_url, calories, expiryDate, storage, note, addMethod, masterIngredientId } = itemData;
        let masterItem = null;

        // 1. Tìm MasterIngredient
        if (masterIngredientId) {
            masterItem = await MasterIngredient.findById(masterIngredientId);
        } else if (name) {
            // Tìm theo tên hoặc từ đồng nghĩa (escape ký tự đặc biệt để tránh lỗi Regex)
            const regexName = new RegExp(`^${escapeRegExp(name.trim())}$`, 'i');
            masterItem = await MasterIngredient.findOne({
                $or: [{ name: { $regex: regexName } }, { synonyms: { $regex: regexName } }]
            });
        }
        if (!masterItem) {
            masterItem = await MasterIngredient.findOneAndUpdate(
                { name: "Khác" },
                {
                    $setOnInsert: {
                        name: "Khác",
                        category: "Khác",
                        nutritionPer100g: { calories: 100 }
                    }
                },
                { upsert: true, new: true } // Tạo mới nếu chưa có, trả về doc mới nhất
            );
        }

        if ((!calories || calories === 0) && masterItem?.nutritionPer100g?.calories) {
            let totalGrams = weight > 0 ? weight : 100;
            calories = Math.round((totalGrams / 100) * masterItem.nutritionPer100g.calories);
        }

        if (!expiryDate && masterItem.defaultStorage) {
            const days = (storage?.toUpperCase().includes('ĐÔNG')) ? (masterItem.defaultStorage.freezer || 30) : (masterItem.defaultStorage.fridge || 3);
            const date = new Date(); date.setDate(date.getDate() + days); expiryDate = date;
        }

        const newItem = new PantryItem({
            user: userId,
            name: name || masterItem.name,
            masterIngredient: masterItem._id,
            quantity: Math.max(0, quantity || 1),
            weight: Math.max(0, weight || 0),
            unit: unit || 'cái',
            calories: Math.max(0, calories || 0),
            expiryDate: expiryDate ? new Date(expiryDate) : null,
            storage: mapStorageToVietnamese(storage),
            addMethod: addMethod || 'MANUAL',
            image_url: image_url || "",
            note: (note || "")
        });
        return await newItem.save();
    },

    async getPantryItems(userId) {
        const items = await PantryItem.find({ user: userId, quantity: { $gt: 0 } })
            .populate('masterIngredient', 'name category image nutritionPer100g synonyms')
            .sort({ expiryDate: 1, createdAt: -1 });

        return items.map(item => {
            let daysLeft = null;
            if (item.expiryDate) {
                const now = new Date();
                const today = new Date(now.getFullYear(), now.getMonth(), now.getDate());
                const expiry = new Date(item.expiryDate.getFullYear(), item.expiryDate.getMonth(), item.expiryDate.getDate());
                daysLeft = Math.ceil((expiry - today) / (1000 * 60 * 60 * 24));
            }
            let statusLabel = (daysLeft !== null && daysLeft < 0) ? "EXPIRED" : (daysLeft <= 2) ? "WARNING" : "GOOD";
            return {
                ...item.toObject(),
                name: item.name || item.masterIngredient?.name || "Món không tên",
                image_url: item.image_url || item.masterIngredient?.image || "",
                category: item.masterIngredient?.category || "Khác",
                days_left: daysLeft,
                status_label: statusLabel
            };
        });
    },

    async updatePantryItem(userId, itemId, updates) {
        if (updates.storage) updates.storage = mapStorageToVietnamese(updates.storage);
        const item = await PantryItem.findOne({ _id: itemId, user: userId });
        if (!item) throw new Error("Item không tồn tại");
        Object.keys(updates).forEach((key) => { item[key] = updates[key]; });
        await item.save();
        return item;
    },

    async deletePantryItem(userId, itemId) {
        return await PantryItem.findOneAndDelete({ _id: itemId, user: userId });
    },

    // --- 3. GET RECIPE SUGGESTIONS ---
    async getUserSuggestions(userId, ingredientsInput, lang, quotaUserId = null) {
        let ingredientsListForAI = [];
        let masterIngredientIds = [];

        // 3.1. Nạp hồ sơ khảo sát (dị ứng, chế độ ăn, mục tiêu calo, bệnh lý) để cá nhân hóa gợi ý
        let userProfile = null;
        if (userId) {
            try {
                userProfile = await UserProfile.findOne({ user: userId }).lean();
            } catch (profileErr) {
                console.warn("⚠️ Could not load user profile for suggestions:", profileErr.message);
            }
        }
        const restrictions = buildRestrictionList(userProfile, userProfile?.ai_foods_to_avoid || []);
        const userContext = formatProfilePromptContext(userProfile, lang);

        // 3.2. Chuẩn bị dữ liệu nguyên liệu
        if (!ingredientsInput || ingredientsInput.length === 0) {
            const items = await PantryItem.find({ user: userId, quantity: { $gt: 0 } })
                .populate('masterIngredient', 'name synonyms');

            masterIngredientIds = items
                .map(item => item.masterIngredient?._id)
                .filter(id => id);

            ingredientsListForAI = items.map(item => {
                const finalName = item.name || item.masterIngredient?.name || "";
                const synonyms = item.masterIngredient?.synonyms || [];
                if (item.masterIngredient?.name === "Khác" || item.masterIngredient?.name === "Other") {
                    return finalName;
                }
                return finalName + (synonyms.length ? ` (${synonyms.join(', ')})` : "");
            });
        } else {
            ingredientsListForAI = ingredientsInput;
        }

        console.log("🔍 Checking ingredients:", ingredientsListForAI);
        let localRecipes = [];
        if (masterIngredientIds.length > 0) {
            const candidates = await Recipe.find({
                "ingredients.masterIngredient": { $in: masterIngredientIds },
                status: 'Đã duyệt'
            })
                .limit(20)
                .lean();
            localRecipes = filterSafeRecipes(candidates, restrictions, {
                preferredCuisines: userProfile?.preferredCuisines || [],
                pantryIngredientIds: masterIngredientIds,
                limit: 5,
            });
        }

        // Nếu tìm thấy món an toàn trong DB, trả về luôn để tiết kiệm token
        if (localRecipes.length > 0) {
            console.log(`✅ Found ${localRecipes.length} safe recipes in DB. Skipping AI.`);
            const mappedDbRecipes = localRecipes.map(r => ({
                _id: r._id,
                name: r.name,
                description: r.description,
                calories: r.nutritionAnalysis?.calories || 0,
                cooking_time: (r.cookTimeMinutes || 0) + " phút",
                difficulty: r.difficulty,
                chef_tips: r.chef_tips,
                image_url: r.image || "",
                ingredients_used: r.ingredients.filter(i =>
                    masterIngredientIds.some(mid => String(mid) === String(i.masterIngredient))
                ),
                all_ingredients: r.ingredients,
                steps: r.steps.map(s => s.description),
                source: 'Database'
            }));

            return mappedDbRecipes;
        }

        // 3.3. Gọi AI với Structured Output Schema + hồ sơ khảo sát + dị ứng nghiêm ngặt
        console.log("🤖 DB not enough. Calling Gemini Structured Model for suggestions...");
        const quotaTarget = quotaUserId || userId;
        await assertAiQuotaAvailable(quotaTarget, lang);
        const prompt = getRecipeSuggestionPrompt(
            ingredientsListForAI,
            userContext,
            [],
            4,
            lang,
            restrictions
        );
        const text = await generateStructuredContent({
            systemInstruction: getRecipeSuggestionSystemInstruction(lang),
            contents: prompt,
            responseSchema: recipeSuggestionSchema,
            temperature: 0.4
        });
        const rawRecipes = safeParseJSON(text);

        if (!rawRecipes || !Array.isArray(rawRecipes)) {
            throw new Error("AI không trả về danh sách công thức hợp lệ");
        }
        await consumeAiQuota(quotaTarget, lang);

        const formattedRecipes = rawRecipes.map(r => {
            let fullDescription = r.description || "";
            if (r.difficulty) fullDescription += `\n(Độ khó: ${r.difficulty})`;
            if (r.chef_tips) fullDescription += `\n💡 Mẹo: ${r.chef_tips}`;

            let cal = parseNumber(r.calories);
            let time = parseCookingTime(r.cooking_time);
            if (cal === 0) {
                const p = parseNumber(r.macros?.protein);
                const c = parseNumber(r.macros?.carbs);
                const f = parseNumber(r.macros?.fat);
                if (p > 0 || c > 0 || f > 0) cal = (p * 4) + (c * 4) + (f * 9);
                else cal = 350;
            }

            const cleanSteps = (r.steps || []).map(s => {
                if (typeof s === 'object') return s.description || JSON.stringify(s);
                return String(s);
            });

            return {
                name: r.name,
                description: fullDescription,
                calories: cal,
                cooking_time: time + " phút",
                difficulty: r.difficulty || "Trung bình",
                chef_tips: r.chef_tips || "",
                ingredients_used: r.ingredients_used || [],
                all_ingredients: r.all_ingredients || [],
                steps: cleanSteps,
                instructions: cleanSteps,
                macros: {
                    protein: parseNumber(r.macros?.protein) || 0,
                    carbs: parseNumber(r.macros?.carbs) || 0,
                    fat: parseNumber(r.macros?.fat) || 0
                },
                image_url: r.image_url || "",
                source: 'AI'
            };
        });

        if (userId) {
            RecipeHistory.create({
                user: userId,
                recipes: formattedRecipes
            }).catch(e => console.error("❌ History Save Error:", e.message));
        }

        return formattedRecipes;
    },

    async getHistory(userId) { return await RecipeHistory.find({ user: userId }).sort({ createdAt: -1 }); },
    async clearAllHistory(userId) { return await RecipeHistory.deleteMany({ user: userId }); },
    async deleteHistoryByIds(userId, ids) { return await RecipeHistory.deleteMany({ _id: { $in: ids }, user: userId }); }
};

module.exports = ScanService;
