/**
 * Script tạo hoặc nâng cấp tài khoản Administrator (role: 1) để đăng nhập Web Admin & duyệt công thức.
 * Cách dùng:
 *   npm run create-admin -- --email=admin@yourdomain.com --password=StrongPassword123 --name="Admin"
 *   (hoặc chạy `npm run create-admin` rồi nhập trực tiếp)
 */
require('dotenv').config();
const readline = require('readline');
const mongoose = require('mongoose');
const User = require('../models/User');
const UserProfile = require('../models/UserProfile');
const Role = require('../models/Role');
const BcryptUtil = require('../utils/BcryptUtils');
const { DEFAULT_ROLES } = require('../seeds/systemDefaults');

const parseCliArgs = (argv) => {
    const parsed = {};
    for (const arg of argv) {
        if (!arg.startsWith('--')) continue;
        const eqIdx = arg.indexOf('=');
        if (eqIdx > 2) {
            const key = arg.slice(2, eqIdx).trim();
            const val = arg.slice(eqIdx + 1).trim();
            parsed[key] = val;
        }
    }
    return parsed;
};

const askQuestion = (rl, question) =>
    new Promise((resolve) => rl.question(question, (ans) => resolve(ans.trim())));

async function findAvailablePlaceholderPhone() {
    for (let i = 0; i < 50; i++) {
        const candidate = `090000${String(i).padStart(4, '0')}`;
        const exists = await User.exists({ phone: candidate });
        if (!exists) return candidate;
    }
    return `09${String(Math.floor(10000000 + Math.random() * 89999999))}`;
}

async function createOrPromoteAdmin({ email, password, username, phone }) {
    const cleanEmail = String(email || '').trim().toLowerCase();
    const cleanPassword = String(password || '');
    const cleanName = String(username || '').trim() || cleanEmail.split('@')[0] || 'Administrator';

    if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(cleanEmail)) {
        throw new Error('Email không hợp lệ.');
    }
    if (cleanPassword.length < 8) {
        throw new Error('Mật khẩu Admin phải có ít nhất 8 ký tự.');
    }

    for (const role of DEFAULT_ROLES) {
        await Role.findByIdAndUpdate(role._id, role, { upsert: true, new: true });
    }

    const existingUser = await User.findOne({ email: cleanEmail }).select('phone').lean();
    const insertPhone = existingUser?.phone
        ? existingUser.phone
        : (String(phone || '').trim() || (await findAvailablePlaceholderPhone()));

    const hashedPassword = await BcryptUtil.hash(cleanPassword);
    const adminUser = await User.findOneAndUpdate(
        { email: cleanEmail },
        {
            $set: {
                email: cleanEmail,
                username: cleanName,
                password: hashedPassword,
                role: 1,
                isVerified: true,
                isSurveyDone: true,
                isBlocked: false,
                blockedReason: '',
                plan: 'pro',
            },
            $setOnInsert: { phone: insertPhone },
        },
        { upsert: true, new: true, setDefaultsOnInsert: true }
    );

    await UserProfile.findOneAndUpdate(
        { user: adminUser._id },
        { $setOnInsert: { user: adminUser._id, goal: 'Quản trị hệ thống' } },
        { upsert: true, setDefaultsOnInsert: true }
    );

    return adminUser;
}

async function main() {
    const args = parseCliArgs(process.argv.slice(2));
    let email = args.email || process.env.ADMIN_EMAIL || '';
    let password = args.password || process.env.ADMIN_PASSWORD || '';
    let username = args.name || args.username || process.env.ADMIN_NAME || '';
    const phone = args.phone || '';

    if (!email || !password) {
        const rl = readline.createInterface({ input: process.stdin, output: process.stdout });
        try {
            if (!email) email = await askQuestion(rl, 'Admin Email: ');
            if (!password) password = await askQuestion(rl, 'Admin Password (>= 8 chars): ');
            if (!username) username = await askQuestion(rl, 'Display Name (optional): ');
        } finally {
            rl.close();
        }
    }

    const uri =
        process.env.MONGODB_URI ||
        `mongodb+srv://${process.env.DB_USER}:${process.env.DB_PASS}@${process.env.DB_SERVER}/${process.env.DB_DATABASE}`;

    await mongoose.connect(uri);
    const admin = await createOrPromoteAdmin({ email, password, username, phone });
    console.log(`✅ Admin account ready: email=${admin.email}, username=${admin.username}, role=${admin.role}`);
    await mongoose.disconnect();
}

if (require.main === module) {
    main().catch(async (err) => {
        console.error('❌ Create admin failed:', err.message);
        await mongoose.disconnect().catch(() => {});
        process.exit(1);
    });
}

module.exports = { parseCliArgs, createOrPromoteAdmin };
