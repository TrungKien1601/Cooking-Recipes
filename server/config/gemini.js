const { GoogleGenAI, Type } = require('@google/genai');

// =========================================================================
// CẤU HÌNH GEMINI AI TẬP TRUNG (SDK CHÍNH THỨC @google/genai)
// =========================================================================
// - Model chính mặc định: gemini-3.8-flash (có thể ghi đè qua biến GEMINI_MODEL trong .env)
// - Model dự phòng (Auto-Fallback): gemini-3.5-flash-lite khi chạm giới hạn 429 hoặc quá tải
// =========================================================================

const PRIMARY_MODEL = process.env.GEMINI_MODEL?.trim() || 'gemini-3.8-flash';
const FALLBACK_MODEL = process.env.GEMINI_FALLBACK_MODEL?.trim() || 'gemini-3.5-flash-lite';
const DEFAULT_MAX_OUTPUT_TOKENS = 4096;
const DEFAULT_TIMEOUT_MS = 30000;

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
 * Parse JSON an toàn từ text trả về của model (bóc fence markdown nếu có)
 */
const parseJsonResponse = (text, fallback = null) => {
    if (!text || typeof text !== 'string') return fallback;
    try {
        return JSON.parse(text);
    } catch {
        try {
            const fenced = text.match(/```(?:json)?\s*([\s\S]*?)\s*```/i);
            const raw = fenced ? fenced[1] : (text.match(/[\{\[][\s\S]*[\}\]]/) || [])[0];
            if (!raw) return fallback;
            return JSON.parse(raw);
        } catch {
            return fallback;
        }
    }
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
        msg.includes('not found') ||
        msg.includes('abort') ||
        msg.includes('timeout')
    );
};

/**
 * Gọi Gemini Structured Output (trả JSON theo responseSchema) kèm systemInstruction,
 * giới hạn token/timeout và Auto-Fallback khi gặp lỗi 429/quá tải/timeout.
 */
const generateStructuredContent = async ({
    contents,
    responseSchema,
    systemInstruction,
    temperature = 0.2,
    maxOutputTokens = DEFAULT_MAX_OUTPUT_TOKENS,
    timeoutMs = DEFAULT_TIMEOUT_MS,
    model = PRIMARY_MODEL,
    fallbackModel = FALLBACK_MODEL,
}) => {
    const ai = getGeminiClient();
    const normalizedContents = normalizeContents(contents);

    const callModel = async (targetModel) => {
        const controller = new AbortController();
        const timer = setTimeout(() => controller.abort(), timeoutMs);
        try {
            const config = {
                responseMimeType: 'application/json',
                responseSchema,
                temperature,
                maxOutputTokens,
                abortSignal: controller.signal,
            };
            if (systemInstruction) {
                config.systemInstruction = systemInstruction;
            }
            const response = await ai.models.generateContent({
                model: targetModel,
                contents: normalizedContents,
                config,
            });
            return response.text;
        } finally {
            clearTimeout(timer);
        }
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
    DEFAULT_MAX_OUTPUT_TOKENS,
    DEFAULT_TIMEOUT_MS,
    getGeminiClient,
    parseJsonResponse,
    shouldFallbackToLite,
    generateStructuredContent,
};
