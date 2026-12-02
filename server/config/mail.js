const nodemailer = require('nodemailer');
const { getDefaultLang } = require('../utils/i18n');

const transporter = nodemailer.createTransport({
    service: "gmail",
    auth: {
        user: process.env.EMAIL_USER,
        pass: process.env.EMAIL_PASS
    }
});

const EmailUtil = {
    async send(email, otp, lang = getDefaultLang()) {
        const isEn = lang === 'en';
        const subject = isEn
            ? 'OTP VERIFICATION CODE (Cooking Recipes)'
            : 'MÃ XÁC THỰC OTP (Cooking Recipes)';

        const htmlBody = isEn
            ? `
            <div style="font-family: Arial, sans-serif; padding: 20px;">
                <h2>Cooking Recipes Account Verification 🍳</h2>
                <p>Your verification code is:</p>
                <h1 style="color: #4CAF50; letter-spacing: 5px;">${otp}</h1>
                <p>This code will expire in 2 minutes.</p>
            </div>
        `
            : `
            <div style="font-family: Arial, sans-serif; padding: 20px;">
                <h2>Xác thực tài khoản Cooking Recipes 🍳</h2>
                <p>Mã xác thực của bạn là:</p>
                <h1 style="color: #4CAF50; letter-spacing: 5px;">${otp}</h1>
                <p>Mã này sẽ hết hạn sau 2 phút.</p>
            </div>
        `;

        const mailOptions = {
            from: `"Cooking Recipes Support" <${process.env.EMAIL_USER}>`,
            to: email,
            subject,
            html: htmlBody
        };
        try {
            await transporter.sendMail(mailOptions);
            return true;
        } catch (err) {
            console.error("Lỗi khi gửi mail:", err);
            return false;
        }
    }
};

module.exports = EmailUtil;