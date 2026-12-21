const axios = require('axios');
const Recipe = require('../../models/Recipe');
const Tag = require('../../models/Tag');
const { buildRecipeSearchFields } = require('../../utils/textNormalize');

const THEMEALDB_BASE = 'https://www.themealdb.com/api/json/v1/1';
const EXTERNAL_ID_PREFIX = 'ext_themealdb_';

const TAG_TO_AREA = {
    'miền bắc': 'Vietnamese',
    'miền trung': 'Vietnamese',
    'miền nam': 'Vietnamese',
    'việt nam': 'Vietnamese',
    'vietnamese': 'Vietnamese',
    'nhật bản': 'Japanese',
    'japanese': 'Japanese',
    'trung hoa': 'Chinese',
    'chinese': 'Chinese',
    'thái lan': 'Thai',
    'thai': 'Thai',
    'âm thực ý': 'Italian',
    'ý / địa trung hải': 'Italian',
    'italian': 'Italian',
    'italian / mediterranean': 'Italian',
    'âu - mỹ': 'American',
    'american': 'American',
    'american / western': 'American',
    'ấn độ': 'Indian',
    'indian': 'Indian',
};

// TheMealDB v1 free không có area "Korean", fallback tìm kiếm theo từ khóa đặc trưng nếu cần
const TAG_TO_KEYWORD_FALLBACK = {
    'hàn quốc': 'bibimbap',
    'korean': 'bibimbap',
};

const AREA_TO_VI_TAG = {
    Vietnamese: 'Miền Nam',
    Japanese: 'Nhật Bản',
    Chinese: 'Trung Hoa',
    Thai: 'Thái Lan',
    Italian: 'Ý / Địa Trung Hải',
    American: 'Âu - Mỹ',
    British: 'Âu - Mỹ',
    French: 'Âu - Mỹ',
    Indian: 'Ấn Độ',
};

const defaultHttp = axios.create({
    baseURL: THEMEALDB_BASE,
    timeout: 4500,
});

const isExternalRecipeId = (id) =>
    typeof id === 'string' && id.startsWith(EXTERNAL_ID_PREFIX);

const extractMealId = (externalIdOrKey) => {
    if (!externalIdOrKey || typeof externalIdOrKey !== 'string') return null;
    const raw = externalIdOrKey
        .replace(/^ext_themealdb_/, '')
        .replace(/^themealdb:/, '')
        .trim();
    return /^\d+$/.test(raw) ? raw : null;
};

const resolveExternalQueryTargets = (tagNames = []) => {
    const areas = [];
    const keywords = [];
    for (const name of tagNames) {
        const key = String(name || '').trim().toLowerCase();
        if (TAG_TO_AREA[key] && !areas.includes(TAG_TO_AREA[key])) {
            areas.push(TAG_TO_AREA[key]);
        } else if (TAG_TO_KEYWORD_FALLBACK[key] && !keywords.includes(TAG_TO_KEYWORD_FALLBACK[key])) {
            keywords.push(TAG_TO_KEYWORD_FALLBACK[key]);
        }
    }
    return { areas, keywords };
};

const parseQuantityAndUnit = (rawMeasure = '') => {
    const clean = String(rawMeasure || '').trim();
    if (!clean) return { quantity: 1, unit: 'phần' };
    const match = clean.match(/^(\d+(?:[./]\d+)?)\s*(.*)$/);
    if (!match) return { quantity: 1, unit: clean };
    let qty = 1;
    if (match[1].includes('/')) {
        const [a, b] = match[1].split('/').map(Number);
        if (a > 0 && b > 0) qty = Number((a / b).toFixed(2));
    } else {
        qty = Number(match[1]) || 1;
    }
    return {
        quantity: qty,
        unit: match[2]?.trim() || 'phần',
    };
};

const parseMealToSummary = (meal, areaLabel = '') => {
    if (!meal || !meal.idMeal) return null;
    const externalKey = `${EXTERNAL_ID_PREFIX}${meal.idMeal}`;
    return {
        _id: externalKey,
        id: externalKey,
        externalId: `themealdb:${meal.idMeal}`,
        name: meal.strMeal || 'International Dish',
        description: meal.strArea
            ? `Ẩm thực ${AREA_TO_VI_TAG[meal.strArea] || meal.strArea}${meal.strCategory ? ` • ${meal.strCategory}` : ''}`
            : (areaLabel ? `Ẩm thực ${areaLabel}` : 'Công thức quốc tế (TheMealDB)'),
        image: meal.strMealThumb || '',
        source: 'TheMealDB',
        status: 'Đã duyệt',
        servings: 2,
        cookTimeMinutes: 30,
        difficulty: 'Trung bình',
        nutritionAnalysis: { calories: 420, protein: 24, carbs: 42, fat: 15, sodium: 400, sugars: 5 },
        regionTags: (meal.strArea && AREA_TO_VI_TAG[meal.strArea])
            ? [{ name: AREA_TO_VI_TAG[meal.strArea], type: 'Vùng miền' }]
            : (areaLabel ? [{ name: areaLabel, type: 'Vùng miền' }] : []),
        mealTimeTags: [],
        dietTags: [],
        dishtypeTags: [],
        isExternal: true,
        isSaved: false,
    };
};

const parseMealDetailToRecipePayload = (meal, { regionTagIds = [] } = {}) => {
    const ingredients = [];
    const searchIngredients = [];
    for (let i = 1; i <= 20; i++) {
        const ingName = meal[`strIngredient${i}`]?.trim();
        if (!ingName) continue;
        const { quantity, unit } = parseQuantityAndUnit(meal[`strMeasure${i}`]);
        ingredients.push({ name: ingName, quantity, unit });
        searchIngredients.push(ingName.toLowerCase());
    }

    const rawSteps = String(meal.strInstructions || '')
        .split(/\r?\n+/)
        .map((line) => line.replace(/^step\s*\d+[:.\s-]*/i, '').trim())
        .filter((line) => line.length > 4);

    const steps = (rawSteps.length > 0 ? rawSteps : ['Sơ chế nguyên liệu và nấu chín theo hướng dẫn chuẩn.'])
        .map((description) => ({ description }));

    const basePayload = {
        name: meal.strMeal || 'International Dish',
        description: `${meal.strArea || 'International'}${meal.strCategory ? ` • ${meal.strCategory}` : ''} recipe.`,
        source: 'TheMealDB',
        externalId: `themealdb:${meal.idMeal}`,
        image: meal.strMealThumb || '',
        video: meal.strYoutube || '',
        servings: 2,
        cookTimeMinutes: Math.min(90, Math.max(15, steps.length * 6)),
        difficulty: steps.length > 6 ? 'Trung bình' : 'Dễ',
        status: 'Đã duyệt',
        chef_tips: meal.strTags ? `Gợi ý tag: ${meal.strTags}` : '',
        ingredients,
        search_ingredients: searchIngredients,
        steps,
        nutritionAnalysis: { calories: 420, protein: 24, carbs: 42, fat: 15, sodium: 400, sugars: 5 },
        regionTags: regionTagIds,
    };

    return {
        ...basePayload,
        ...buildRecipeSearchFields(basePayload),
    };
};

const ExternalRecipeService = {
    TAG_TO_AREA,
    AREA_TO_VI_TAG,
    EXTERNAL_ID_PREFIX,
    isExternalRecipeId,
    extractMealId,
    resolveExternalQueryTargets,
    parseMealToSummary,
    parseMealDetailToRecipePayload,

    async searchExternalRecipes({ search = '', regionTagNames = [], excludeExternalIds = new Set(), limit = 6 } = {}, httpClient = defaultHttp) {
        try {
            const collected = [];
            const seenMealIds = new Set();

            const pushMeals = (meals, areaLabel = '') => {
                if (!Array.isArray(meals)) return;
                for (const meal of meals) {
                    if (!meal?.idMeal) continue;
                    const extId = `themealdb:${meal.idMeal}`;
                    if (seenMealIds.has(meal.idMeal) || excludeExternalIds.has(extId)) continue;
                    seenMealIds.add(meal.idMeal);
                    const summary = parseMealToSummary(meal, areaLabel);
                    if (summary) collected.push(summary);
                    if (collected.length >= limit) break;
                }
            };

            if (search && search.trim()) {
                const { data } = await httpClient.get('/search.php', { params: { s: search.trim() } });
                pushMeals(data?.meals);
            }

            if (collected.length < limit && Array.isArray(regionTagNames) && regionTagNames.length > 0) {
                const { areas, keywords } = resolveExternalQueryTargets(regionTagNames);
                for (const area of areas) {
                    if (collected.length >= limit) break;
                    const { data } = await httpClient.get('/filter.php', { params: { a: area } });
                    pushMeals(data?.meals, AREA_TO_VI_TAG[area] || area);
                }
                for (const kw of keywords) {
                    if (collected.length >= limit) break;
                    const { data } = await httpClient.get('/search.php', { params: { s: kw } });
                    pushMeals(data?.meals, 'Hàn Quốc');
                }
            }

            return collected.slice(0, limit);
        } catch (err) {
            console.warn('⚠️ TheMealDB fallback skipped:', err.message);
            return [];
        }
    },

    async getOrMaterializeExternalRecipe(externalKey, httpClient = defaultHttp) {
        const mealId = extractMealId(externalKey);
        if (!mealId) return null;

        const externalId = `themealdb:${mealId}`;
        const existing = await Recipe.findOne({ externalId })
            .populate('author', 'name avatar email')
            .populate('ingredients.masterIngredient', 'name image category nutritionPer100g')
            .populate('mealTimeTags dietTags regionTags dishtypeTags');
        if (existing) return existing;

        const { data } = await httpClient.get('/lookup.php', { params: { i: mealId } });
        const meal = Array.isArray(data?.meals) ? data.meals[0] : null;
        if (!meal) return null;

        let regionTagIds = [];
        const viTagName = AREA_TO_VI_TAG[meal.strArea];
        if (viTagName) {
            const matchedTags = await Tag.find({ type: 'Vùng miền', name: viTagName }).select('_id').lean();
            regionTagIds = matchedTags.map((t) => t._id);
        }

        const payload = parseMealDetailToRecipePayload(meal, { regionTagIds });
        const saved = await Recipe.findOneAndUpdate(
            { externalId },
            { $setOnInsert: payload },
            { upsert: true, new: true, setDefaultsOnInsert: true }
        );

        return await Recipe.findById(saved._id)
            .populate('author', 'name avatar email')
            .populate('ingredients.masterIngredient', 'name image category nutritionPer100g')
            .populate('mealTimeTags dietTags regionTags dishtypeTags');
    },
};

module.exports = ExternalRecipeService;
