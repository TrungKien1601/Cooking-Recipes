const rateLimit = require('express-rate-limit');

// 1. Limiter dành riêng cho các API gọi Gemini AI (Bảo vệ chi phí & hạn ngạch quota)
const aiLimiter = rateLimit({
    windowMs: 60 * 1000, // 1 phút
    max: 20, // Tối đa 20 request / phút / IP
    standardHeaders: true,
    legacyHeaders: false,
    message: {
        success: false,
        message: 'Bạn đang gửi yêu cầu AI quá nhanh. Vui lòng đợi 1 phút rồi thử lại nhé!'
    }
});

// 2. Limiter dành cho Authentication (Chống brute-force mật khẩu)
const authLimiter = rateLimit({
    windowMs: 15 * 60 * 1000, // 15 phút
    max: 30, // Tối đa 30 lần đăng nhập/đăng ký trong 15 phút
    standardHeaders: true,
    legacyHeaders: false,
    message: {
        success: false,
        message: 'Đã vượt quá số lần thử đăng nhập cho phép. Vui lòng thử lại sau 15 phút.'
    }
});

// 3. Limiter bảo vệ toàn bộ API chung
const generalLimiter = rateLimit({
    windowMs: 15 * 60 * 1000, // 15 phút
    max: 600, // 600 request / 15 phút / IP
    standardHeaders: true,
    legacyHeaders: false,
    message: {
        success: false,
        message: 'Lưu lượng truy cập quá lớn từ thiết bị này. Vui lòng thử lại sau.'
    }
});

module.exports = {
    aiLimiter,
    authLimiter,
    generalLimiter
};
