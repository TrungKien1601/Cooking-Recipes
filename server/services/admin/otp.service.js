const Otp = require('../../models/Otp');

const OtpService = {
    async createOtp(email, otpCode) {
        const normalizedEmail = email.toLowerCase().trim();
        const filter = { email: normalizedEmail };
        const update = { otp: otpCode, resetToken: null, createdAt: new Date() };
        const option = { upsert: true, new: true, setDefaultsOnInsert: true };
        return await Otp.findOneAndUpdate(filter, update, option);
    },

    async findOtpByEmail(email, otp) {
        if (!email || !otp) return null;
        const query = { email: email.toLowerCase().trim(), otp };
        return await Otp.findOne(query).exec();
    },

    /**
     * Đánh dấu OTP đã được xác thực thành công và cấp token đặt lại mật khẩu dùng 1 lần.
     */
    async markOtpVerifiedAndIssueToken(email, resetToken) {
        const normalizedEmail = email.toLowerCase().trim();
        return await Otp.findOneAndUpdate(
            { email: normalizedEmail },
            { otp: null, resetToken, createdAt: new Date() },
            { new: true }
        ).exec();
    },

    async verifyResetToken(email, resetToken) {
        if (!email || !resetToken) return null;
        return await Otp.findOne({
            email: email.toLowerCase().trim(),
            resetToken
        }).exec();
    },

    async deleteOtpByEmail(email) {
        if (!email) return null;
        return await Otp.findOneAndDelete({ email: email.toLowerCase().trim() }).exec();
    }
};

module.exports = OtpService;
