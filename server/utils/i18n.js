// =========================================================================
// BILINGUAL I18N & STATUS NORMALIZATION HELPERS (EN / VI)
// =========================================================================

const normalizeLangCode = (value) => {
    if (!value || typeof value !== 'string') return null;
    const lower = value.trim().toLowerCase();
    if (lower.startsWith('en')) return 'en';
    if (lower.startsWith('vi')) return 'vi';
    return null;
};

const getDefaultLang = () => {
    return normalizeLangCode(process.env.APP_DEFAULT_LANG) || 'vi';
};

/**
 * Xác định ngôn ngữ cho request theo thứ tự ưu tiên:
 * ?lang -> body.lang -> header x-lang -> Accept-Language -> APP_DEFAULT_LANG
 */
const resolveLang = (req) => {
    if (!req) return getDefaultLang();
    return (
        normalizeLangCode(req.query?.lang) ||
        normalizeLangCode(req.body?.lang) ||
        normalizeLangCode(req.headers?.['x-lang']) ||
        normalizeLangCode(req.headers?.['accept-language']) ||
        getDefaultLang()
    );
};

const STATUS_MAP = {
    pending: 'Chờ duyệt',
    'chờ duyệt': 'Chờ duyệt',
    approved: 'Đã duyệt',
    'đã duyệt': 'Đã duyệt',
    rejected: 'Từ chối',
    'từ chối': 'Từ chối',
};

/**
 * Chuẩn hóa trạng thái công thức (hỗ trợ cả tiếng Anh & tiếng Việt) về giá trị lưu MongoDB
 */
const normalizeRecipeStatus = (status) => {
    if (!status || typeof status !== 'string') return null;
    return STATUS_MAP[status.trim().toLowerCase()] || null;
};

module.exports = {
    getDefaultLang,
    resolveLang,
    normalizeLangCode,
    normalizeRecipeStatus,
};
