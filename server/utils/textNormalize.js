/**
 * Helpers chuẩn hóa chuỗi tiếng Việt / quốc tế phục vụ tìm kiếm không dấu,
 * không phân biệt hoa thường và tách từ đồng nhất.
 */

const escapeRegExp = (str = '') => String(str).replace(/[.*+?^${}()|[\]\\]/g, '\\$&');

const normalizeSearchText = (value = '') => {
    if (value === null || value === undefined) return '';
    return String(value)
        .replace(/[đĐ]/g, 'd')
        .normalize('NFD')
        .replace(/[\u0300-\u036f]/g, '')
        .toLowerCase()
        .replace(/[^a-z0-9\s]/g, ' ')
        .replace(/\s+/g, ' ')
        .trim();
};

const buildRecipeSearchFields = (recipeLike = {}) => {
    const nameNormalized = normalizeSearchText(recipeLike.name || '');
    const ingredientsText = Array.isArray(recipeLike.ingredients)
        ? recipeLike.ingredients.map((item) => item?.name || '').filter(Boolean).join(' ')
        : '';
    const searchNormalized = normalizeSearchText(
        `${recipeLike.name || ''} ${recipeLike.description || ''} ${ingredientsText}`
    );

    return { nameNormalized, searchNormalized };
};

module.exports = {
    escapeRegExp,
    normalizeSearchText,
    buildRecipeSearchFields,
};
