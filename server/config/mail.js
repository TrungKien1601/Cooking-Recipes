const nodemailer = require('nodemailer');
const { getDefaultLang } = require('../utils/i18n');

const RESEND_API_URL = 'https://api.resend.com/emails';
const DEFAULT_RESEND_FROM = 'Cooking Recipes <onboarding@resend.dev>';
const GOOGLE_TOKEN_URL = 'https://oauth2.googleapis.com/token';
const GMAIL_SEND_URL = 'https://gmail.googleapis.com/gmail/v1/users/me/messages/send';

const stripHeaderBreaks = (val = '') => String(val).replace(/[\r\n]+/g, '').trim();

const buildMimeMessage = ({ from, to, subject, text, html }) => {
    const encodedSubject = `=?UTF-8?B?${Buffer.from(subject, 'utf8').toString('base64')}?=`;
    const headers = [];
    if (from) {
        headers.push(`From: Cooking Recipes <${stripHeaderBreaks(from)}>`);
    }
    headers.push(
        `To: ${stripHeaderBreaks(to)}`,
        `Subject: ${encodedSubject}`,
        `Date: ${new Date().toUTCString()}`,
        'MIME-Version: 1.0'
    );

    if (text) {
        const boundary = `cr_${Date.now().toString(36)}_${Math.random().toString(36).slice(2, 10)}`;
        headers.push(
            `Content-Type: multipart/alternative; boundary="${boundary}"`,
            '',
            `--${boundary}`,
            'Content-Type: text/plain; charset=UTF-8',
            'Content-Transfer-Encoding: base64',
            '',
            Buffer.from(text, 'utf8').toString('base64'),
            `--${boundary}`,
            'Content-Type: text/html; charset=UTF-8',
            'Content-Transfer-Encoding: base64',
            '',
            Buffer.from(html, 'utf8').toString('base64'),
            `--${boundary}--`
        );
    } else {
        headers.push(
            'Content-Type: text/html; charset=UTF-8',
            'Content-Transfer-Encoding: base64',
            '',
            Buffer.from(html, 'utf8').toString('base64')
        );
    }
    return headers.join('\r\n');
};

/**
 * Send email over HTTPS (port 443) via Gmail REST API + OAuth2 refresh token — works on Render Free without a custom domain.
 */
const sendViaGmailApi = async ({ to, from, subject, text, html, clientId, clientSecret, refreshToken, fetchFn = fetch }) => {
    const controller = new AbortController();
    const timer = setTimeout(() => controller.abort(), 10000);
    try {
        const tokenRes = await fetchFn(GOOGLE_TOKEN_URL, {
            method: 'POST',
            headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
            body: new URLSearchParams({
                client_id: clientId,
                client_secret: clientSecret,
                refresh_token: refreshToken,
                grant_type: 'refresh_token',
            }).toString(),
            signal: controller.signal,
        });

        if (!tokenRes.ok) {
            const errText = await tokenRes.text().catch(() => '');
            console.error(`Lỗi lấy access token Gmail API (${tokenRes.status}):`, errText);
            return false;
        }

        const tokenData = await tokenRes.json();
        const accessToken = tokenData?.access_token;
        if (!accessToken) {
            console.error('Lỗi Gmail API: không nhận được access_token.');
            return false;
        }

        const raw = Buffer.from(buildMimeMessage({ from, to, subject, text, html }), 'utf8').toString('base64url');
        const sendRes = await fetchFn(GMAIL_SEND_URL, {
            method: 'POST',
            headers: {
                Authorization: `Bearer ${accessToken}`,
                'Content-Type': 'application/json',
            },
            body: JSON.stringify({ raw }),
            signal: controller.signal,
        });

        if (!sendRes.ok) {
            const errText = await sendRes.text().catch(() => '');
            console.error(`Lỗi Gmail API (${sendRes.status}):`, errText);
            return false;
        }
        return true;
    } catch (err) {
        console.error('Lỗi khi gửi mail qua Gmail API:', err);
        return false;
    } finally {
        clearTimeout(timer);
    }
};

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
        ? 'Your Cooking Recipes verification code'
        : 'Mã xác thực Cooking Recipes';

    const text = isEn
        ? `Hello,\n\nYour Cooking Recipes verification code is: ${otp}\nThis code will expire in 2 minutes.\n\nIf you did not request this code, you can safely ignore this email.\n\nCooking Recipes`
        : `Xin chào,\n\nMã xác thực Cooking Recipes của bạn là: ${otp}\nMã có hiệu lực trong 2 phút.\n\nNếu bạn không yêu cầu mã này, bạn có thể bỏ qua email này.\n\nCooking Recipes`;

    const html = isEn
        ? `
            <div style="font-family: Arial, sans-serif; line-height: 1.6; color: #1f2937; max-width: 480px; margin: 0 auto; padding: 24px;">
                <h2 style="margin: 0 0 12px; color: #111827;">Cooking Recipes Verification</h2>
                <p style="margin: 0 0 16px;">Hello, please use the code below to verify your account:</p>
                <div style="font-size: 28px; font-weight: 700; letter-spacing: 6px; color: #9A3412; padding: 12px 16px; background: #FFFBEB; border: 1px solid #FDE68A; border-radius: 8px; display: inline-block;">${otp}</div>
                <p style="margin: 16px 0 0;">This code will expire in 2 minutes.</p>
                <p style="margin: 16px 0 0; font-size: 13px; color: #6b7280;">If you did not request this code, you can safely ignore this email.</p>
            </div>
        `
        : `
            <div style="font-family: Arial, sans-serif; line-height: 1.6; color: #1f2937; max-width: 480px; margin: 0 auto; padding: 24px;">
                <h2 style="margin: 0 0 12px; color: #111827;">Xác thực tài khoản Cooking Recipes</h2>
                <p style="margin: 0 0 16px;">Xin chào, bạn vui lòng nhập mã dưới đây để xác thực tài khoản:</p>
                <div style="font-size: 28px; font-weight: 700; letter-spacing: 6px; color: #9A3412; padding: 12px 16px; background: #FFFBEB; border: 1px solid #FDE68A; border-radius: 8px; display: inline-block;">${otp}</div>
                <p style="margin: 16px 0 0;">Mã có hiệu lực trong 2 phút.</p>
                <p style="margin: 16px 0 0; font-size: 13px; color: #6b7280;">Nếu bạn không yêu cầu mã này, bạn có thể bỏ qua email này.</p>
            </div>
        `;

    return { subject, text, html };
};

/**
 * Send email over HTTPS (port 443) via Resend API — works on Render Free where SMTP ports 25/465/587 are blocked.
 */
const sendViaResend = async ({ to, subject, text, html, apiKey, from, fetchFn = fetch }) => {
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
                ...(text ? { text } : {}),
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
    sendViaGmailApi,
    buildMimeMessage,

    async send(email, otp, lang = getDefaultLang()) {
        const { subject, text, html } = buildOtpEmail(otp, lang);
        const resendKey = process.env.RESEND_API_KEY?.trim();
        const resendFrom = process.env.RESEND_FROM?.trim();
        const gmailClientId = process.env.GMAIL_CLIENT_ID?.trim();
        const gmailClientSecret = process.env.GMAIL_CLIENT_SECRET?.trim();
        const gmailRefreshToken = process.env.GMAIL_REFRESH_TOKEN?.trim();
        const hasGmailApi = Boolean(gmailClientId && gmailClientSecret && gmailRefreshToken);

        // Verified custom domain on Resend takes priority when explicitly configured.
        if (resendKey && resendFrom) {
            return sendViaResend({
                to: email,
                subject,
                text,
                html,
                apiKey: resendKey,
                from: resendFrom,
            });
        }

        if (hasGmailApi) {
            return sendViaGmailApi({
                to: email,
                from: process.env.EMAIL_USER?.trim(),
                subject,
                text,
                html,
                clientId: gmailClientId,
                clientSecret: gmailClientSecret,
                refreshToken: gmailRefreshToken,
            });
        }

        if (resendKey) {
            return sendViaResend({
                to: email,
                subject,
                text,
                html,
                apiKey: resendKey,
                from: DEFAULT_RESEND_FROM,
            });
        }

        const mailOptions = {
            from: `"Cooking Recipes" <${process.env.EMAIL_USER}>`,
            to: email,
            subject,
            text,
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