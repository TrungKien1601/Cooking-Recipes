/**
 * Script khởi tạo dữ liệu hệ thống tối thiểu (chỉ Roles + Tags có thứ tự),
 * KHÔNG tạo công thức mẫu. Phù hợp cho app mới hoặc môi trường production sạch.
 * Chạy: npm run seed:system
 */
require('dotenv').config();
const mongoose = require('mongoose');
const Role = require('../models/Role');
const Tag = require('../models/Tag');
const { DEFAULT_ROLES, DEFAULT_TAGS } = require('./systemDefaults');

async function seedSystem() {
    const uri =
        process.env.MONGODB_URI ||
        `mongodb+srv://${process.env.DB_USER}:${process.env.DB_PASS}@${process.env.DB_SERVER}/${process.env.DB_DATABASE}`;

    await mongoose.connect(uri);

    for (const role of DEFAULT_ROLES) {
        await Role.findByIdAndUpdate(role._id, role, { upsert: true, new: true });
    }

    for (const tag of DEFAULT_TAGS) {
        await Tag.findOneAndUpdate(
            { name: tag.name, type: tag.type },
            { $set: { order: tag.order }, $setOnInsert: { name: tag.name, type: tag.type } },
            { upsert: true, new: true }
        );
    }

    const [roleCount, tagCount] = await Promise.all([Role.countDocuments(), Tag.countDocuments()]);
    console.log(`✅ System defaults ready: Roles=${roleCount}, Tags=${tagCount} (0 sample recipes created).`);
    await mongoose.disconnect();
}

if (require.main === module) {
    seedSystem().catch(async (err) => {
        console.error('❌ System seed failed:', err);
        await mongoose.disconnect().catch(() => {});
        process.exit(1);
    });
}

module.exports = { seedSystem };
