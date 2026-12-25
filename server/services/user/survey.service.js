const User = require('../../models/User');
const UserProfile = require('../../models/UserProfile');
const tagsData = require('../../models/Tag');
const Recipe = require('../../models/Recipe');
const {
    generateMealPlanPrompt,
    buildMealPlanSchema,
    getMealPlanSystemInstruction,
} = require('../../utils/SurveyPrompt');
const {
    splitRestrictions,
    buildRestrictionList,
    computeMacroTargets,
    filterSafeRecipes,
} = require('../../utils/personalization');
const { generateStructuredContent, parseJsonResponse } = require('../../config/gemini');
const { assertAiQuotaAvailable, consumeAiQuota } = require('./quota.service');
const { DEFAULT_SURVEY_OPTIONS } = require('../../seeds/systemDefaults');

const parseNumber = (value) => {
    if (typeof value === 'number') return value;
    if (!value) return 0;
    const match = value.toString().match(/(\d+(\.\d+)?)/);
    return match ? parseFloat(match[0]) : 0;
};

const calculateMetrics = (weight, height, age, gender, goal) => {
    const w = Number(weight);
    const h = Number(height) / 100;
    const a = Number(age);

    const bmi = Number((w / (h * h)).toFixed(1));
    let bmiStatus = "Bình thường";
    if (bmi < 18.5) bmiStatus = "Thiếu cân";
    else if (bmi < 23) bmiStatus = "Bình thường";
    else if (bmi < 25) bmiStatus = "Thừa cân";
    else if (bmi < 30) bmiStatus = "Béo phì độ I";
    else bmiStatus = "Béo phì độ II";

    let bmr = 10 * w + 6.25 * (h * 100) - 5 * a;
    bmr += (gender?.toLowerCase() === 'nam' || gender?.toLowerCase() === 'male') ? 5 : -161;

    const tdee = Math.round(bmr * 1.375);
    let targetCalories = tdee;

    const lowerGoal = (goal || '').toLowerCase();
    if (goal === 'Giảm cân' || lowerGoal.includes('giảm') || lowerGoal.includes('lose')) {
        targetCalories = Math.round(tdee * 0.85);
    } else if (goal && (goal.includes('Tăng') || lowerGoal.includes('gain') || lowerGoal.includes('muscle'))) {
        targetCalories = Math.round(tdee * 1.10);
    }

    return { bmi, bmiStatus, targetCalories: Math.max(1200, targetCalories), numAge: a };
};

const SurveyService = {
    async getSurveyOptions(lang = 'vi') {
        const isEn = lang === 'en';
        const fallbackPreset = DEFAULT_SURVEY_OPTIONS[isEn ? 'en' : 'vi'];
        const viDefaults = DEFAULT_SURVEY_OPTIONS.vi;

        const allTags = await tagsData.find({}).sort({ order: 1, createdAt: 1 }).lean();
        const typeMapping = {
            'Tình trạng sức khoẻ': 'healthConditions',
            'Chế độ ăn kiêng': 'diets',
            'Thói quen': 'habits',
            'Mục tiêu dinh dưỡng': 'goals',
            'Dị ứng': 'exclusions',
            'Vùng miền': 'cuisines',
        };

        const grouped = allTags.reduce((acc, item) => {
            const key = typeMapping[item.type];
            if (key) {
                if (!acc[key]) acc[key] = [];
                if (!acc[key].includes(item.name)) {
                    acc[key].push(item.name);
                }
            }
            return acc;
        }, {});

        const keys = ['healthConditions', 'diets', 'habits', 'goals', 'exclusions', 'cuisines'];
        for (const key of keys) {
            const dbList = grouped[key] || [];
            if (dbList.length === 0) {
                grouped[key] = [...fallbackPreset[key]];
            } else if (isEn) {
                const viSet = new Set(viDefaults[key]);
                const hasOnlyViDefaults = dbList.every((name) => viSet.has(name));
                if (hasOnlyViDefaults) {
                    grouped[key] = [...fallbackPreset[key]];
                }
            }
        }

        return grouped;
    },

    async processSurveySubmission(userId, surveyData, lang = 'vi') {
        const user = await User.findById(userId);
        if (!user) throw new Error("User not found");

        const {
            weight, height, age, gender, goal, habits,
            healthConditions, diets, preferredCuisines, food_restrictions, exclusions,
            allergies, target_weight, targetWeight: rawTargetWeight,
        } = surveyData;

        const targetWeightVal = Number(target_weight ?? rawTargetWeight) || null;
        const { bmi, bmiStatus, targetCalories, numAge } = calculateMetrics(weight, height, age, gender, goal);
        const parsedAllergies = splitRestrictions([food_restrictions, ...(Array.isArray(allergies) ? allergies : [allergies])]);
        const parsedExclusions = splitRestrictions(exclusions);

        const prompt = generateMealPlanPrompt({
            gender, age: numAge, weight, targetWeight: targetWeightVal,
            bmi, bmiStatus, goal, targetCalories,
            healthConditions, habits, diets, preferredCuisines,
            exclusions: parsedExclusions,
            otherRestrictions: parsedAllergies.join(', '),
            lang,
        });

        let aiData = null;
        try {
            // Pre-check quota without decrementing so failed AI calls never cost user credits
            await assertAiQuotaAvailable(userId, lang);
            const text = await generateStructuredContent({
                systemInstruction: getMealPlanSystemInstruction(lang),
                contents: prompt,
                responseSchema: buildMealPlanSchema(lang),
                temperature: 0.3,
            });
            const parsed = parseJsonResponse(text);
            if (!parsed || typeof parsed !== 'object') {
                throw new Error('AI meal plan JSON invalid');
            }
            aiData = parsed;
            if (Array.isArray(aiData.mealSuggestions) && aiData.mealSuggestions.length > 0) {
                await consumeAiQuota(userId, lang);
            }
        } catch (e) {
            if (e.code === 'AI_QUOTA_EXCEEDED' || e.statusCode === 402) throw e;
            console.error("AI Generation Error:", e.message);
            const fallbackMacros = computeMacroTargets(targetCalories, goal);
            aiData = {
                nutritionTargets: fallbackMacros,
                recommendations: [
                    lang === 'en'
                        ? "Maintain balanced meals and regular physical activity."
                        : "Hãy ăn uống cân bằng và tập thể dục đều đặn.",
                ],
                foodsToAvoid: splitRestrictions([...parsedExclusions, ...parsedAllergies]),
                mealSuggestions: [],
            };
        }

        const cal = parseNumber(aiData.nutritionTargets?.calories) || targetCalories;
        const fallbackMacros = computeMacroTargets(cal, goal);
        const defaultWater = lang === 'en' ? '2.0 - 2.5 L' : '2.0 - 2.5 lít';
        const nutritionTargets = {
            calories: cal,
            protein: parseNumber(aiData.nutritionTargets?.protein) || fallbackMacros.protein,
            carbs: parseNumber(aiData.nutritionTargets?.carbs) || fallbackMacros.carbs,
            fat: parseNumber(aiData.nutritionTargets?.fat) || fallbackMacros.fat,
            water: String(aiData.nutritionTargets?.water || '').trim() || defaultWater,
            bmi,
            bmiStatus,
            tdee: targetCalories,
        };

        const restrictions = buildRestrictionList(
            { exclusions: parsedExclusions, allergies: parsedAllergies },
            aiData.foodsToAvoid || []
        );

        // Safety first: never trust the LLM alone on allergens — filter AI mealSuggestions with expanded tokens too.
        const rawMealSuggestions = Array.isArray(aiData.mealSuggestions) ? aiData.mealSuggestions : [];
        const safeMealSuggestions = filterSafeRecipes(rawMealSuggestions, restrictions, {
            limit: Math.max(10, rawMealSuggestions.length),
        });

        const updateData = {
            weight: { value: Number(weight), unit: 'kg' },
            height: { value: Number(height), unit: 'cm' },
            ...(targetWeightVal ? { targetWeight: targetWeightVal } : {}),
            age: Number(age),
            gender,
            goal,
            habits,
            healthConditions,
            diets,
            preferredCuisines: Array.isArray(preferredCuisines) ? preferredCuisines : [],
            exclusions: parsedExclusions,
            allergies: parsedAllergies,
            nutritionTargets,
            ai_recommendations: aiData.recommendations || [],
            ai_foods_to_avoid: aiData.foodsToAvoid || [],
            ai_meal_suggestions: safeMealSuggestions,
        };

        await Promise.all([
            UserProfile.findOneAndUpdate(
                { user: userId },
                { $set: updateData },
                { new: true, upsert: true, setDefaultsOnInsert: true }
            ),
            User.findByIdAndUpdate(userId, { isSurveyDone: true }),
        ]);

        let filteredRecipes = [];
        try {
            // Safety first: always filter approved recipes in memory with accent-insensitive whole-token matching
            // and never fall back to unfiltered allergen-containing dishes.
            const candidates = await Recipe.find({ status: 'Đã duyệt' })
                .select('name image description ingredients nutritionAnalysis cookTimeMinutes difficulty servings mealTimeTags dietTags regionTags dishtypeTags')
                .populate('mealTimeTags dietTags regionTags dishtypeTags', 'name type')
                .limit(120)
                .lean();

            filteredRecipes = filterSafeRecipes(candidates, restrictions, {
                preferredCuisines: updateData.preferredCuisines,
                limit: 20,
            });
        } catch (error) {
            console.error("Lỗi khi lọc công thức:", error);
            filteredRecipes = [];
        }

        return {
            nutrition: nutritionTargets,
            recommendations: updateData.ai_recommendations,
            foodsToAvoid: updateData.ai_foods_to_avoid,
            mealSuggestions: updateData.ai_meal_suggestions,
            filteredRecipes,
        };
    },
};

module.exports = SurveyService;
