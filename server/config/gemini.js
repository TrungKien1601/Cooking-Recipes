const { GoogleGenAI, Type } = require('@google/genai');
require('dotenv').config();

// =========================================================================
// CẤU HÌNH GEMINI AI TẬP TRUNG (SDK CHÍNH THỨC @google/genai)
// =========================================================================
// - Model chính mặc định: gemini-3.8-flash (có thể ghi đè qua biến GEMINI_MODEL trong .env)
// - Model dự phòng (Auto-Fallback): gemini-3.5-flash-lite khi Free Tier chạm giới hạn 429 hoặc quá tải
// =========================================================================

const PRIMARY_MODEL = process.env.GEMINI_MODEL?.trim() || 'gemini-3.8-flash';
const FALLBACK_MODEL = process.env.GEMINI_FALLBACK_MODEL?.trim() || 'gemini-3.5-flash-lite';

let cachedClient = null;
let cachedApiKey = null;

/**
 * Khởi tạo GoogleGenAI client dùng riêng GEMINI_API_KEY
 * (Tạm ẩn GOOGLE_API_KEY lúc khởi tạo để SDK không cảnh báo nhầm với key Google Custom Search)
 */
const getGeminiClient = () => {
    const apiKey = process.env.GEMINI_API_KEY?.trim();
    if (!apiKey) {
        throw new Error('Thiếu GEMINI_API_KEY trong file .env');
    }

    if (cachedClient && cachedApiKey === apiKey) {
        return cachedClient;
    }

    const previousGoogleKey = process.env.GOOGLE_API_KEY;
    if (previousGoogleKey !== undefined) {
        delete process.env.GOOGLE_API_KEY;
    }

    try {
        cachedClient = new GoogleGenAI({ apiKey });
        cachedApiKey = apiKey;
        return cachedClient;
    } finally {
        if (previousGoogleKey !== undefined) {
            process.env.GOOGLE_API_KEY = previousGoogleKey;
        }
    }
};

/**
 * Chuẩn hóa input contents (hỗ trợ cả string đơn lẫn mảng [prompt, { inlineData }])
 */
const normalizeContents = (contents) => {
    if (!Array.isArray(contents)) {
        return contents;
    }
    return contents.map((part) => (typeof part === 'string' ? { text: part } : part));
};

/**
 * Kiểm tra xem lỗi có nên kích hoạt fallback sang model nhẹ hơn hay không
 */
const shouldFallbackToLite = (error) => {
    const status = error?.status || error?.statusCode;
    if ([404, 429, 500, 503].includes(status)) {
        return true;
    }
    const msg = String(error?.message || '').toLowerCase();
    return (
        msg.includes('429') ||
        msg.includes('quota') ||
        msg.includes('rate') ||
        msg.includes('resource_exhausted') ||
        msg.includes('overloaded') ||
        msg.includes('unavailable') ||
        msg.includes('not found')
    );
};

/**
 * Gọi Gemini Structured Output (trả JSON theo responseSchema) kèm Auto-Fallback khi gặp lỗi 429/quá tải.
 */
const generateStructuredContent = async ({
    contents,
    responseSchema,
    temperature = 0.2,
    model = PRIMARY_MODEL,
    fallbackModel = FALLBACK_MODEL,
}) => {
    const ai = getGeminiClient();
    const normalizedContents = normalizeContents(contents);

    const callModel = async (targetModel) => {
        const response = await ai.models.generateContent({
            model: targetModel,
            contents: normalizedContents,
            config: {
                responseMimeType: 'application/json',
                responseSchema,
                temperature,
            },
        });
        return response.text;
    };

    try {
        return await callModel(model);
    } catch (primaryError) {
        if (fallbackModel && fallbackModel !== model && shouldFallbackToLite(primaryError)) {
            console.warn(
                `⚠️ Gemini [${model}] gặp giới hạn/lỗi (${primaryError.message}). Đang tự fallback sang [${fallbackModel}]...`
            );
            return await callModel(fallbackModel);
        }
        throw primaryError;
    }
};

module.exports = {
    Type,
    PRIMARY_MODEL,
    FALLBACK_MODEL,
    getGeminiClient,
    generateStructuredContent,
};
