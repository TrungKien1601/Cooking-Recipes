const User = require('../../models/User');

// =========================================================================
// QUẢN LÝ HẠN MỨC AI THEO NGÀY (FREE vs PRO MONETIZATION)
// =========================================================================

const getDailyFreeLimit = () => {
    const parsed = parseInt(process.env.FREE_AI_DAILY_LIMIT, 10);
    return Number.isFinite(parsed) && parsed > 0 ? parsed : 5;
};

const getTodayKey = () => new Date().toISOString().slice(0, 10);

const isProActive = (user) => {
    if (!user || user.plan !== 'pro') return false;
    if (!user.planExpiresAt) return true;
    return new Date(user.planExpiresAt) > new Date();
};

const buildQuotaSnapshot = (user) => {
    const pro = isProActive(user);
    const today = getTodayKey();
    const dailyLimit = getDailyFreeLimit();
    const usedToday = user && user.aiUsageDate === today ? (user.aiUsageCount || 0) : 0;

    return {
        plan: pro ? 'pro' : 'free',
        planExpiresAt: user?.planExpiresAt || null,
        dailyLimit: pro ? null : dailyLimit,
        usedToday,
        remaining: pro ? null : Math.max(0, dailyLimit - usedToday),
        resetDate: today,
    };
};

const createQuotaExceededError = (limit, today, lang = 'vi') => {
    const isEn = lang === 'en';
    const err = new Error(
        isEn
            ? `You have reached today's free limit of ${limit} AI scans/generations. Upgrade to Pro for unlimited access.`
            : `Bạn đã dùng hết ${limit} lượt AI miễn phí hôm nay. Nâng cấp gói Pro để sử dụng không giới hạn.`
    );
    err.statusCode = 402;
    err.code = 'AI_QUOTA_EXCEEDED';
    err.quota = {
        plan: 'free',
        dailyLimit: limit,
        usedToday: limit,
        remaining: 0,
        resetDate: today,
    };
    return err;
};

/**
 * Kiểm tra user còn lượt AI trước khi gọi Gemini (KHÔNG trừ lượt nếu chưa gọi thành công).
 */
const assertAiQuotaAvailable = async (userId, lang = 'vi') => {
    if (!userId) return null;

    const user = await User.findById(userId)
        .select('plan planExpiresAt aiUsageCount aiUsageDate')
        .lean();

    if (!user) return null;
    if (isProActive(user)) return buildQuotaSnapshot(user);

    const snapshot = buildQuotaSnapshot(user);
    if (snapshot.remaining <= 0) {
        throw createQuotaExceededError(snapshot.dailyLimit, snapshot.resetDate, lang);
    }
    return snapshot;
};

/**
 * Trừ 1 lượt AI nguyên tử (atomic update chống race condition).
 * Chỉ nên gọi SAU KHI Gemini trả về kết quả hợp lệ để tránh trừ oan khi lỗi mạng/AI.
 */
const consumeAiQuota = async (userId, lang = 'vi') => {
    if (!userId) return null;

    const user = await User.findById(userId)
        .select('plan planExpiresAt aiUsageCount aiUsageDate')
        .lean();

    if (!user) return null;
    if (isProActive(user)) return buildQuotaSnapshot(user);

    const today = getTodayKey();
    const limit = getDailyFreeLimit();

    if (user.aiUsageDate !== today) {
        await User.updateOne(
            { _id: userId, aiUsageDate: { $ne: today } },
            { $set: { aiUsageCount: 0, aiUsageDate: today } }
        );
    }

    const updated = await User.findOneAndUpdate(
        { _id: userId, aiUsageDate: today, aiUsageCount: { $lt: limit } },
        { $inc: { aiUsageCount: 1 } },
        { new: true }
    )
        .select('plan planExpiresAt aiUsageCount aiUsageDate')
        .lean();

    if (!updated) {
        throw createQuotaExceededError(limit, today, lang);
    }

    return buildQuotaSnapshot(updated);
};

// Giữ export tương thích ngược cho các caller/test cũ
const assertAndConsumeAiQuota = consumeAiQuota;

const getAiQuotaForUser = async (userId) => {
    const user = await User.findById(userId)
        .select('plan planExpiresAt aiUsageCount aiUsageDate')
        .lean();
    if (!user) {
        throw new Error('Không tìm thấy tài khoản.');
    }
    return buildQuotaSnapshot(user);
};

module.exports = {
    getDailyFreeLimit,
    getTodayKey,
    isProActive,
    buildQuotaSnapshot,
    assertAiQuotaAvailable,
    consumeAiQuota,
    assertAndConsumeAiQuota,
    getAiQuotaForUser,
};
