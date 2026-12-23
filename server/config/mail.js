const nodemailer = require('nodemailer');
const { getDefaultLang } = require('../utils/i18n');

const RESEND_API_URL = 'https://api.resend.com/emails';
const DEFAULT_RESEND_FROM = 'Cooking Recipes Support <onboarding@resend.dev>';

const transporter = nodemailer.createTransport({
    service: 'gmail',
    connectionTimeout: 10000,
    greetingTimeout: 10000,
    socketTimeout: 15000,
    auth: {
        user: process.env.EMAIL_USER,
        pass: process.env.EMAIL_PASS,
    },
});

const buildOtpEmail = (otp, lang = getDefaultLang()) => {
    const isEn = lang === 'en';
    const subject = isEn
        ? 'OTP VERIFICATION CODE (Cooking Recipes)'
        : 'MÃ XÁC THỰC OTP (Cooking Recipes)';

    const html = isEn
        ? `
            <div style="font-family: Arial, sans-serif; padding: 20px;">
                <h2>Cooking Recipes Account Verification 🍳</h2>
                <p>Your verification code is:</p>
                <h1 style="color: #9A3412; letter-spacing: 5px;">${otp}</h1>
                <p>This code will expire in 2 minutes.</p>
            </div>
        `
        : `
            <div style="font-family: Arial, sans-serif; padding: 20px;">
                <h2>Xác thực tài khoản Cooking Recipes 🍳</h2>
                <p>Mã xác thực của bạn là:</p>
                <h1 style="color: #9A3412; letter-spacing: 5px;">${otp}</h1>
                <p>Mã này sẽ hết hạn sau 2 phút.</p>
            </div>
        `;

    return { subject, html };
};

/**
 * Send email over HTTPS (port 443) via Resend API — works on Render Free where SMTP ports 25/465/587 are blocked.
 */
const sendViaResend = async ({ to, subject, html, apiKey, from, fetchFn = fetch }) => {
    const controller = new AbortController();
    const timer = setTimeout(() => controller.abort(), 10000);
    try {
        const res = await fetchFn(RESEND_API_URL, {
            method: 'POST',
            headers: {
                Authorization: `Bearer ${apiKey}`,
                'Content-Type': 'application/json',
            },
            body: JSON.stringify({
                from: from || DEFAULT_RESEND_FROM,
                to: [to],
                subject,
                html,
            }),
            signal: controller.signal,
        });

        if (!res.ok) {
            const errText = await res.text().catch(() => '');
            console.error(`Lỗi Resend API (${res.status}):`, errText);
            return false;
        }
        return true;
    } catch (err) {
        console.error('Lỗi khi gửi mail qua Resend:', err);
        return false;
    } finally {
        clearTimeout(timer);
    }
};

const EmailUtil = {
    sendViaResend,

    async send(email, otp, lang = getDefaultLang()) {
        const { subject, html } = buildOtpEmail(otp, lang);
        const resendKey = process.env.RESEND_API_KEY?.trim();

        if (resendKey) {
            return sendViaResend({
                to: email,
                subject,
                html,
                apiKey: resendKey,
                from: process.env.RESEND_FROM?.trim() || DEFAULT_RESEND_FROM,
            });
        }

        const mailOptions = {
            from: `"Cooking Recipes Support" <${process.env.EMAIL_USER}>`,
            to: email,
            subject,
            html,
        };
        try {
            await transporter.sendMail(mailOptions);
            return true;
        } catch (err) {
            console.error('Lỗi khi gửi mail:', err);
            return false;
        }
    },
};

module.exports = EmailUtil;