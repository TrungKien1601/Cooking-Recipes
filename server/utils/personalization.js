const { normalizeSearchText } = require('./textNormalize');

const GENERIC_EMPTY_VALUES = new Set(['khong', 'khong co', 'none', 'nil', 'n/a', 'na', 'null']);

/**
 * Strips control chars and XML fence brackets so user free-text cannot break prompt delimiters.
 */
const sanitizeUserText = (input, maxLen = 180) => {
    if (input === null || input === undefined) return '';
    return String(input)
        .replace(/[\u0000-\u001F\u007F]/g, ' ')
        .replace(/[<>]/g, '')
        .replace(/\s+/g, ' ')
        .trim()
        .slice(0, maxLen);
};

/**
 * Splits a string on common separators only outside parentheses so values like
 * "Hải sản (Tôm, cua)" stay grouped cleanly instead of tearing parens apart.
 */
const splitOutsideParens = (text) => {
    const parts = [];
    let current = '';
    let depth = 0;
    for (const ch of String(text)) {
        if (ch === '(' || ch === '[') {
            depth += 1;
            current += ch;
        } else if ((ch === ')' || ch === ']') && depth > 0) {
            depth -= 1;
            current += ch;
        } else if (depth === 0 && /[,;\n/|]/.test(ch)) {
            parts.push(current);
            current = '';
        } else {
            current += ch;
        }
    }
    parts.push(current);
    return parts;
};

/**
 * Splits string or array restriction inputs on commas/semicolons/newlines (outside parens) and deduplicates cleanly.
 */
const splitRestrictions = (input) => {
    const rawItems = Array.isArray(input) ? input : [input];
    const seen = new Set();
    const result = [];

    for (const raw of rawItems) {
        if (!raw) continue;
        const parts = splitOutsideParens(raw);
        for (const part of parts) {
            const cleaned = sanitizeUserText(part, 80);
            const norm = normalizeSearchText(cleaned);
            if (!norm || GENERIC_EMPTY_VALUES.has(norm) || seen.has(norm)) continue;
            seen.add(norm);
            result.push(cleaned);
        }
    }

    return result;
};

const COOKING_STATE_MODIFIERS = new Set([
    'luoc', 'hap', 'chien', 'xao', 'nuong', 'rim', 'kho', 'tuoi', 'song', 'chin',
    'boiled', 'fried', 'grilled', 'steamed', 'baked', 'roasted', 'fresh', 'raw', 'cooked',
]);

/**
 * Expands labels like "Hải sản (Tôm, cua)" into normalized match tokens
 * ["hai san tom cua", "hai san", "tom", "cua"] so hidden sub-allergens are caught,
 * while ignoring cooking-method qualifiers like "(luộc)" in "tôm (luộc)".
 */
const expandRestrictionTokens = (raw) => {
    const tokens = [];
    const text = String(raw || '');
    const full = normalizeSearchText(text);
    const outside = normalizeSearchText(text.replace(/[\(\[][^\)\]]*[\)\]]/g, ' '));
    if (full.length >= 2) tokens.push(full);
    if (outside.length >= 2) tokens.push(outside);

    const parenMatches = text.match(/[\(\[]([^\)\]]+)[\)\]]/g) || [];
    for (const group of parenMatches) {
        const inner = group.slice(1, -1);
        for (const item of inner.split(/[,;\n/|]+/)) {
            const norm = normalizeSearchText(item);
            if (
                norm.length >= 2 &&
                !GENERIC_EMPTY_VALUES.has(norm) &&
                !COOKING_STATE_MODIFIERS.has(norm)
            ) {
                tokens.push(norm);
            }
        }
    }
    return tokens;
};

/**
 * Builds deduplicated allergen/exclusion terms from a user profile and optional short AI avoid terms.
 */
const buildRestrictionList = (profile = {}, extraTerms = []) => {
    const shortExtras = (Array.isArray(extraTerms) ? extraTerms : [])
        .map((t) => sanitizeUserText(t, 40))
        .filter((t) => t && t.length <= 25);

    return splitRestrictions([
        ...(Array.isArray(profile?.exclusions) ? profile.exclusions : []),
        ...(Array.isArray(profile?.allergies) ? profile.allergies : []),
        profile?.food_restrictions,
        ...shortExtras,
    ]);
};

/**
 * Calculates macro gram targets whose calories align with targetCalories (4P + 4C + 9F).
 */
const computeMacroTargets = (targetCalories, goal = '') => {
    const cal = Math.max(1200, Math.round(Number(targetCalories) || 1800));
    const lowerGoal = normalizeSearchText(goal);

    let ratios = { p: 0.25, c: 0.45, f: 0.30 };
    if (lowerGoal.includes('giam') || lowerGoal.includes('lose') || lowerGoal.includes('cut')) {
        ratios = { p: 0.30, c: 0.40, f: 0.30 };
    } else if (
        lowerGoal.includes('tang') ||
        lowerGoal.includes('gain') ||
        lowerGoal.includes('muscle') ||
        lowerGoal.includes('bulk')
    ) {
        ratios = { p: 0.28, c: 0.47, f: 0.25 };
    }

    const protein = Math.round((cal * ratios.p) / 4);
    const carbs = Math.round((cal * ratios.c) / 4);
    const fat = Math.round((cal * ratios.f) / 9);
    return { calories: cal, protein, carbs, fat };
};

/**
 * Accent-insensitive whole-token matcher so "bo" catches "Thịt bò" without hitting "Bông cải".
 */
const recipeContainsRestriction = (recipe, normalizedRestrictions) => {
    if (!recipe || normalizedRestrictions.length === 0) return false;
    const parts = [
        recipe.name || '',
        ...(Array.isArray(recipe.ingredients)
            ? recipe.ingredients.map((i) => (typeof i === 'string' ? i : i?.name || ''))
            : []),
    ];
    const haystack = ` ${parts.map((p) => normalizeSearchText(p)).filter(Boolean).join(' ')} `;
    return normalizedRestrictions.some((needle) => haystack.includes(` ${needle} `));
};

/**
 * Filters out any recipe matching restrictions (never falls back to unsafe dishes)
 * and ranks safe dishes by preferred cuisine tags and matched pantry ingredients.
 */
const filterSafeRecipes = (
    recipes,
    restrictions = [],
    { preferredCuisines = [], pantryIngredientIds = [], limit = 20 } = {}
) => {
    const normalizedRestrictions = splitRestrictions(restrictions)
        .flatMap((r) => expandRestrictionTokens(r))
        .filter((r, idx, arr) => r.length >= 2 && arr.indexOf(r) === idx);

    const normalizedCuisines = new Set(
        (Array.isArray(preferredCuisines) ? preferredCuisines : [])
            .map((c) => normalizeSearchText(c))
            .filter(Boolean)
    );
    const pantryIdSet = new Set((pantryIngredientIds || []).map((id) => String(id)));

    const safe = (Array.isArray(recipes) ? recipes : []).filter(
        (recipe) => !recipeContainsRestriction(recipe, normalizedRestrictions)
    );

    const scored = safe.map((recipe) => {
        let score = 0;
        if (normalizedCuisines.size > 0 && Array.isArray(recipe.regionTags)) {
            const hasCuisine = recipe.regionTags.some((tag) => {
                const tagName = typeof tag === 'object' ? tag?.name : '';
                return tagName && normalizedCuisines.has(normalizeSearchText(tagName));
            });
            if (hasCuisine) score += 10;
        }
        if (pantryIdSet.size > 0 && Array.isArray(recipe.ingredients)) {
            for (const ing of recipe.ingredients) {
                const mid = ing?.masterIngredient?._id || ing?.masterIngredient;
                if (mid && pantryIdSet.has(String(mid))) score += 2;
            }
        }
        return { recipe, score };
    });

    scored.sort((a, b) => b.score - a.score);
    return scored.slice(0, limit).map((item) => item.recipe);
};

/**
 * Formats a UserProfile into a compact, injection-safe prompt summary for pantry/recipe AI calls.
 */
const formatProfilePromptContext = (profile, lang = 'vi') => {
    if (!profile) return '';
    const isEn = lang === 'en';
    const lines = [];

    if (profile.goal) {
        lines.push(`${isEn ? 'Goal' : 'Mục tiêu'}: ${sanitizeUserText(profile.goal, 80)}`);
    }
    const cal = Number(profile.nutritionTargets?.calories) || 0;
    if (cal > 0) {
        lines.push(
            `${isEn ? 'Daily calorie target' : 'Calo mục tiêu/ngày'}: ${cal} kcal (~${Math.round(cal * 0.3)} kcal/${isEn ? 'main meal' : 'bữa chính'})`
        );
    }
    if (Array.isArray(profile.diets) && profile.diets.length > 0) {
        lines.push(
            `${isEn ? 'Diets' : 'Chế độ ăn'}: ${profile.diets.map((d) => sanitizeUserText(d, 50)).filter(Boolean).join(', ')}`
        );
    }
    if (Array.isArray(profile.healthConditions) && profile.healthConditions.length > 0) {
        lines.push(
            `${isEn ? 'Health conditions' : 'Tình trạng sức khỏe'}: ${profile.healthConditions.map((h) => sanitizeUserText(h, 60)).filter(Boolean).join(', ')}`
        );
    }
    if (Array.isArray(profile.preferredCuisines) && profile.preferredCuisines.length > 0) {
        lines.push(
            `${isEn ? 'Preferred cuisines' : 'Ẩm thực yêu thích'}: ${profile.preferredCuisines.map((c) => sanitizeUserText(c, 50)).filter(Boolean).join(', ')}`
        );
    }
    if (Array.isArray(profile.habits) && profile.habits.length > 0) {
        lines.push(
            `${isEn ? 'Eating habits' : 'Thói quen'}: ${profile.habits.map((h) => sanitizeUserText(h, 50)).filter(Boolean).join(', ')}`
        );
    }

    return lines.join('\n');
};

module.exports = {
    sanitizeUserText,
    splitRestrictions,
    buildRestrictionList,
    computeMacroTargets,
    recipeContainsRestriction,
    filterSafeRecipes,
    formatProfilePromptContext,
};
