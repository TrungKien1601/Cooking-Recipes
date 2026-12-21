// File: server/services/user/util.service.js
const axios = require('axios');
const Recipe = require('../../models/Recipe');
const { normalizeSearchText, escapeRegExp } = require('../../utils/textNormalize');

const CACHE_TTL_MS = 12 * 60 * 60 * 1000;
const MAX_CACHE_ENTRIES = 300;
const GOOGLE_COOLDOWN_MS = 30 * 60 * 1000;

const imageCache = new Map();
let googleBlockedUntil = 0;

const VN_TO_EN_FOOD_KEYWORDS = [
    ['ca hoi', 'salmon'],
    ['uc ga', 'chicken'],
    ['thit ga', 'chicken'],
    ['ga ', 'chicken'],
    [' ga', 'chicken'],
    ['thit bo', 'beef'],
    ['bo ', 'beef'],
    ['thit heo', 'pork'],
    ['thit lon', 'pork'],
    ['suon', 'pork'],
    ['tom', 'shrimp'],
    ['hai san', 'seafood'],
    ['trung', 'egg'],
    ['dau hu', 'tofu'],
    ['dau phu', 'tofu'],
    ['mi y', 'pasta'],
    ['pasta', 'pasta'],
    ['salad', 'salad'],
    ['goi', 'salad'],
    ['ca ri', 'curry'],
    ['canh', 'soup'],
    ['sup', 'soup'],
    ['chao', 'soup'],
    ['com', 'rice'],
    ['ca ', 'fish'],
    ['banh', 'cake'],
];

const SPECIFIC_VIET_DISHES = [
    'pho', 'bun bo', 'bun cha', 'bun dau', 'banh mi', 'banh xeo',
    'goi cuon', 'cha gio', 'com tam', 'hu tieu', 'mi quang', 'cao lau',
];

const isPlaceholderValue = (val) =>
    !val || typeof val !== 'string' || !val.trim() || val.trim().startsWith('your_');

const isValidRasterUrl = (url) => {
    if (!url || typeof url !== 'string') return false;
    const lower = url.toLowerCase();
    if (!lower.startsWith('http://') && !lower.startsWith('https://')) return false;
    if (lower.includes('placehold.co/') && !/\.(png|jpe?g|webp)/i.test(lower)) return false;
    if (/(\.svg|\.ico|flag_|logo|icon)/i.test(lower)) return false;
    return true;
};

const extractEnglishFoodKeyword = (normalizedQuery) => {
    for (const [vnKey, enWord] of VN_TO_EN_FOOD_KEYWORDS) {
        if (normalizedQuery.includes(vnKey)) return enWord;
    }
    const tokens = normalizedQuery.split(' ').filter((w) => w.length >= 3);
    return tokens[0] || '';
};

const setCachedImage = (key, value) => {
    if (imageCache.size >= MAX_CACHE_ENTRIES) {
        const firstKey = imageCache.keys().next().value;
        if (firstKey !== undefined) imageCache.delete(firstKey);
    }
    imageCache.set(key, { url: value, expiresAt: Date.now() + CACHE_TTL_MS });
};

const getCachedImage = (key) => {
    const entry = imageCache.get(key);
    if (!entry) return null;
    if (Date.now() > entry.expiresAt) {
        imageCache.delete(key);
        return null;
    }
    return entry.url;
};

const searchGoogleCustomSearch = async (query, httpClient) => {
    const apiKey = process.env.GOOGLE_API_KEY;
    const cxId = process.env.GOOGLE_CX_ID;
    if (isPlaceholderValue(apiKey) || isPlaceholderValue(cxId) || Date.now() < googleBlockedUntil) {
        return '';
    }

    try {
        const { data } = await httpClient.get('https://www.googleapis.com/customsearch/v1', {
            params: {
                q: query,
                cx: cxId.trim(),
                key: apiKey.trim(),
                searchType: 'image',
                num: 1,
                imgSize: 'large',
                imgType: 'photo',
            },
            timeout: 4500,
        });
        const link = data?.items?.[0]?.link || '';
        return isValidRasterUrl(link) ? link : '';
    } catch (error) {
        const status = error.response?.status;
        if (status === 400 || status === 403 || status === 429) {
            googleBlockedUntil = Date.now() + GOOGLE_COOLDOWN_MS;
        }
        console.warn('⚠️ Google Image Search skipped:', error.response?.data?.error?.message || error.message);
        return '';
    }
};

const searchLocalDatabaseImage = async (normalizedQuery) => {
    if (!normalizedQuery) return '';
    try {
        const tokens = normalizedQuery.split(' ').filter((t) => t.length >= 2).slice(0, 3);
        if (tokens.length === 0) return '';
        const regex = new RegExp(tokens.map(escapeRegExp).join('.*'), 'i');
        const recipe = await Recipe.findOne({
            status: 'Đã duyệt',
            image: { $regex: '^https?://' },
            $or: [{ nameNormalized: regex }, { searchNormalized: regex }],
        })
            .select('image')
            .lean();
        if (recipe && isValidRasterUrl(recipe.image) && !recipe.image.includes('placehold.co/')) {
            return recipe.image;
        }
        return '';
    } catch (_) {
        return '';
    }
};

const searchTheMealDbImage = async (rawQuery, normalizedQuery, httpClient) => {
    const candidates = [rawQuery.trim()];
    const mappedKeyword = extractEnglishFoodKeyword(normalizedQuery);
    if (mappedKeyword && !candidates.includes(mappedKeyword)) {
        candidates.push(mappedKeyword);
    }

    for (const term of candidates) {
        if (!term) continue;
        try {
            const { data } = await httpClient.get('https://www.themealdb.com/api/json/v1/1/search.php', {
                params: { s: term },
                timeout: 4000,
            });
            const meal = Array.isArray(data?.meals) ? data.meals.find((m) => isValidRasterUrl(m?.strMealThumb)) : null;
            if (meal?.strMealThumb) return meal.strMealThumb;
        } catch (_) {
            // Tiếp tục nguồn tiếp theo
        }
    }
    return '';
};

const searchWikipediaImage = async (query, lang = 'vi', httpClient) => {
    try {
        const cleanTerm = query.replace(/\bmón ăn\b/gi, '').trim();
        if (!cleanTerm) return '';
        const endpoint = `https://${lang}.wikipedia.org/w/api.php`;
        const { data } = await httpClient.get(endpoint, {
            params: {
                action: 'query',
                generator: 'search',
                gsrsearch: cleanTerm,
                gsrlimit: 4,
                prop: 'pageimages',
                format: 'json',
                piprop: 'thumbnail',
                pithumbsize: 600,
            },
            headers: { 'User-Agent': 'CookingRecipesApp/1.0' },
            timeout: 4000,
        });

        const pages = Object.values(data?.query?.pages || {}).sort((a, b) => (a.index || 99) - (b.index || 99));
        for (const page of pages) {
            const src = page?.thumbnail?.source || '';
            if (isValidRasterUrl(src)) return src;
        }
        return '';
    } catch (_) {
        return '';
    }
};

const utilService = {
    clearCache: () => {
        imageCache.clear();
        googleBlockedUntil = 0;
    },

    findImageFromGoogle: async (query, httpClient = axios) => {
        const cleanQuery = String(query || '').trim();
        if (!cleanQuery) return '';

        const normalized = normalizeSearchText(cleanQuery);
        const cacheKey = normalized || cleanQuery.toLowerCase();
        const cached = getCachedImage(cacheKey);
        if (cached !== null) return cached;

        // 1. Google Custom Search (chỉ gọi nếu key còn hợp lệ)
        const googleUrl = await searchGoogleCustomSearch(cleanQuery, httpClient);
        if (googleUrl) {
            setCachedImage(cacheKey, googleUrl);
            return googleUrl;
        }

        // 2. Ảnh từ DB nội bộ (món thật user/admin đã upload)
        const localUrl = await searchLocalDatabaseImage(normalized);
        if (localUrl) {
            setCachedImage(cacheKey, localUrl);
            return localUrl;
        }

        // 3. Nếu là món đặc trưng Việt Nam -> ưu tiên Wikipedia VI trước TheMealDB
        const isSpecificVietDish = SPECIFIC_VIET_DISHES.some((d) => normalized.includes(d));
        if (isSpecificVietDish) {
            const wikiViUrl = await searchWikipediaImage(cleanQuery, 'vi', httpClient);
            if (wikiViUrl) {
                setCachedImage(cacheKey, wikiViUrl);
                return wikiViUrl;
            }
        }

        // 4. TheMealDB (ảnh món ăn thật .jpg miễn phí, không giới hạn 45s/IP như Pollinations)
        const mealDbUrl = await searchTheMealDbImage(cleanQuery, normalized, httpClient);
        if (mealDbUrl) {
            setCachedImage(cacheKey, mealDbUrl);
            return mealDbUrl;
        }

        // 5. Fallback Wikipedia EN/VI
        const wikiUrl =
            (await searchWikipediaImage(cleanQuery, 'vi', httpClient)) ||
            (await searchWikipediaImage(cleanQuery, 'en', httpClient));
        if (wikiUrl) {
            setCachedImage(cacheKey, wikiUrl);
            return wikiUrl;
        }

        // 6. Chỉ dùng Pollinations nếu user có POLLINATIONS_API_KEY riêng; ngược lại trả '' để UI render fallback sạch
        const pollinationsKey = process.env.POLLINATIONS_API_KEY?.trim();
        if (pollinationsKey) {
            const polliUrl = `https://image.pollinations.ai/prompt/${encodeURIComponent(cleanQuery + ' cooked dish photo')}?nologo=true&key=${encodeURIComponent(pollinationsKey)}`;
            setCachedImage(cacheKey, polliUrl);
            return polliUrl;
        }

        return '';
    },
};

module.exports = utilService;
