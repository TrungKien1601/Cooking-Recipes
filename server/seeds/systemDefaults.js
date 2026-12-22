const Role = require('../models/Role');
const Tag = require('../models/Tag');

const DEFAULT_ROLES = [
    { _id: 1, roleName: 'Administrator' },
    { _id: 2, roleName: 'Moderator' },
    { _id: 3, roleName: 'User' },
];

/**
 * Danh sách Tag hệ thống mặc định (được sắp xếp theo trường `order`).
 * Lưu ý giữ nguyên chính tả enum `'Tình trạng sức khoẻ'` theo models/Tag.js.
 */
const DEFAULT_TAGS = [
    // 1. Tình trạng sức khoẻ
    { name: 'Dạ dày / Trào ngược', type: 'Tình trạng sức khoẻ', order: 1 },
    { name: 'Tiểu đường', type: 'Tình trạng sức khoẻ', order: 2 },
    { name: 'Cao huyết áp', type: 'Tình trạng sức khoẻ', order: 3 },
    { name: 'Mỡ máu / Tim mạch', type: 'Tình trạng sức khoẻ', order: 4 },
    { name: 'Gout', type: 'Tình trạng sức khoẻ', order: 5 },
    { name: 'Đang mang thai / Cho con bú', type: 'Tình trạng sức khoẻ', order: 6 },
    { name: 'Không có', type: 'Tình trạng sức khoẻ', order: 99 },

    // 2. Dị ứng
    { name: 'Hải sản (Tôm, cua)', type: 'Dị ứng', order: 1 },
    { name: 'Đậu phộng / Hạt', type: 'Dị ứng', order: 2 },
    { name: 'Sữa / Lactose', type: 'Dị ứng', order: 3 },
    { name: 'Trứng', type: 'Dị ứng', order: 4 },
    { name: 'Gluten / Lúa mì', type: 'Dị ứng', order: 5 },
    { name: 'Đậu nành', type: 'Dị ứng', order: 6 },
    { name: 'Không có', type: 'Dị ứng', order: 99 },

    // 3. Thói quen
    { name: 'Hay bỏ bữa sáng', type: 'Thói quen', order: 1 },
    { name: 'Ăn khuya', type: 'Thói quen', order: 2 },
    { name: 'Ăn vặt nhiều', type: 'Thói quen', order: 3 },
    { name: 'Uống ít nước', type: 'Thói quen', order: 4 },
    { name: 'Ăn nhanh / Ít nhai', type: 'Thói quen', order: 5 },
    { name: 'Ăn mặn', type: 'Thói quen', order: 6 },
    { name: 'Ăn đồ ngọt nhiều', type: 'Thói quen', order: 7 },
    { name: 'Ăn uống điều độ', type: 'Thói quen', order: 99 },

    // 4. Chế độ ăn kiêng
    { name: 'Ăn mặn (Bình thường)', type: 'Chế độ ăn kiêng', order: 1 },
    { name: 'Eat Clean', type: 'Chế độ ăn kiêng', order: 2 },
    { name: 'Ăn chay (Vegetarian)', type: 'Chế độ ăn kiêng', order: 3 },
    { name: 'Ăn thuần chay (Vegan)', type: 'Chế độ ăn kiêng', order: 4 },
    { name: 'Low-Carb', type: 'Chế độ ăn kiêng', order: 5 },
    { name: 'Keto', type: 'Chế độ ăn kiêng', order: 6 },
    { name: 'Giàu đạm (High-Protein)', type: 'Chế độ ăn kiêng', order: 7 },

    // 5. Mục tiêu dinh dưỡng
    { name: 'Giảm cân', type: 'Mục tiêu dinh dưỡng', order: 1 },
    { name: 'Giữ dáng / Sống khỏe', type: 'Mục tiêu dinh dưỡng', order: 2 },
    { name: 'Tăng cơ', type: 'Mục tiêu dinh dưỡng', order: 3 },
    { name: 'Tăng cân', type: 'Mục tiêu dinh dưỡng', order: 4 },

    // 6. Giờ ăn (Recipe filter)
    { name: 'Bữa sáng', type: 'Giờ ăn', order: 1 },
    { name: 'Bữa trưa', type: 'Giờ ăn', order: 2 },
    { name: 'Bữa tối', type: 'Giờ ăn', order: 3 },
    { name: 'Ăn vặt', type: 'Giờ ăn', order: 4 },

    // 7. Vùng miền & Ẩm thực (ưu tiên Việt Nam)
    { name: 'Miền Bắc', type: 'Vùng miền', order: 1 },
    { name: 'Miền Trung', type: 'Vùng miền', order: 2 },
    { name: 'Miền Nam', type: 'Vùng miền', order: 3 },
    { name: 'Miền Tây', type: 'Vùng miền', order: 4 },
    { name: 'Tây Nguyên', type: 'Vùng miền', order: 5 },
    { name: 'Cơm nhà dân dã', type: 'Vùng miền', order: 6 },
    { name: 'Món nước (Phở, Bún, Mì)', type: 'Vùng miền', order: 7 },
    { name: 'Hàn Quốc', type: 'Vùng miền', order: 8 },
    { name: 'Nhật Bản', type: 'Vùng miền', order: 9 },
    { name: 'Trung Hoa', type: 'Vùng miền', order: 10 },
    { name: 'Thái Lan', type: 'Vùng miền', order: 11 },

    // 8. Cách chế biến
    { name: 'Nướng / Áp chảo', type: 'Cách chế biến', order: 1 },
    { name: 'Xào / Rim', type: 'Cách chế biến', order: 2 },
    { name: 'Luộc / Hấp', type: 'Cách chế biến', order: 3 },
    { name: 'Canh / Súp', type: 'Cách chế biến', order: 4 },
    { name: 'Trộn / Salad', type: 'Cách chế biến', order: 5 },

    // 9. Loại nguyên liệu & 10. Danh mục thực phẩm
    { name: 'Thịt & Gia cầm', type: 'Danh mục thực phẩm', order: 1 },
    { name: 'Hải sản', type: 'Danh mục thực phẩm', order: 2 },
    { name: 'Rau củ & Trái cây', type: 'Danh mục thực phẩm', order: 3 },
    { name: 'Ngũ cốc, Trứng & Sữa', type: 'Danh mục thực phẩm', order: 4 },
    { name: 'Gia vị & Thảo mộc', type: 'Loại nguyên liệu', order: 1 },
    { name: 'Thực phẩm tươi sống', type: 'Loại nguyên liệu', order: 2 },
    { name: 'Đồ khô & Ngũ cốc', type: 'Loại nguyên liệu', order: 3 },
];

const DEFAULT_SURVEY_OPTIONS = {
    vi: {
        healthConditions: [
            'Dạ dày / Trào ngược',
            'Tiểu đường',
            'Cao huyết áp',
            'Mỡ máu / Tim mạch',
            'Gout',
            'Đang mang thai / Cho con bú',
            'Không có',
        ],
        exclusions: [
            'Hải sản (Tôm, cua)',
            'Đậu phộng / Hạt',
            'Sữa / Lactose',
            'Trứng',
            'Gluten / Lúa mì',
            'Đậu nành',
            'Không có',
        ],
        habits: [
            'Hay bỏ bữa sáng',
            'Ăn khuya',
            'Ăn vặt nhiều',
            'Uống ít nước',
            'Ăn nhanh / Ít nhai',
            'Ăn mặn',
            'Ăn đồ ngọt nhiều',
            'Ăn uống điều độ',
        ],
        diets: [
            'Ăn mặn (Bình thường)',
            'Eat Clean',
            'Ăn chay (Vegetarian)',
            'Ăn thuần chay (Vegan)',
            'Low-Carb',
            'Keto',
            'Giàu đạm (High-Protein)',
        ],
        goals: [
            'Giảm cân',
            'Giữ dáng / Sống khỏe',
            'Tăng cơ',
            'Tăng cân',
        ],
        cuisines: [
            'Miền Bắc',
            'Miền Trung',
            'Miền Nam',
            'Miền Tây',
            'Tây Nguyên',
            'Cơm nhà dân dã',
            'Món nước (Phở, Bún, Mì)',
            'Hàn Quốc',
            'Nhật Bản',
            'Trung Hoa',
            'Thái Lan',
        ],
    },
    en: {
        healthConditions: [
            'Acid Reflux / Gastric',
            'Diabetes',
            'Hypertension',
            'High Cholesterol',
            'Low Sodium',
            'Pregnancy / Nursing',
            'None',
        ],
        exclusions: [
            'Shellfish',
            'Peanuts / Tree Nuts',
            'Dairy / Lactose',
            'Eggs',
            'Gluten / Wheat',
            'Soy',
            'None',
        ],
        habits: [
            'Skip Breakfast',
            'Late-Night Snacking',
            'Frequent Snacking',
            'Low Water Intake',
            'Eating Too Fast',
            'High Salt Intake',
            'Sweet Cravings',
            'Balanced Routine',
        ],
        diets: [
            'Balanced (Omnivore)',
            'Eat Clean',
            'Vegetarian',
            'Vegan',
            'Low-Carb',
            'Keto',
            'High-Protein',
        ],
        goals: [
            'Lose Weight',
            'Maintain Wellness',
            'Build Muscle',
            'Gain Weight',
        ],
        cuisines: [
            'Northern Vietnamese',
            'Central Vietnamese',
            'Southern Vietnamese',
            'Mekong Delta',
            'Central Highlands',
            'Vietnamese Homestyle',
            'Noodle Soups',
            'Korean',
            'Japanese',
            'Chinese',
            'Thai',
        ],
    },
};

/**
 * Tự động nạp Roles & Tags hệ thống nếu database đang trống (an toàn, idempotent).
 */
async function ensureSystemDefaults() {
    const [roleCount, tagCount] = await Promise.all([
        Role.countDocuments(),
        Tag.countDocuments(),
    ]);

    if (roleCount === 0) {
        await Role.bulkWrite(
            DEFAULT_ROLES.map((r) => ({
                updateOne: {
                    filter: { _id: r._id },
                    update: { $setOnInsert: r },
                    upsert: true,
                },
            }))
        );
        console.log(`🌱 Auto-seeded ${DEFAULT_ROLES.length} default Roles.`);
    }

    if (tagCount === 0) {
        await Tag.bulkWrite(
            DEFAULT_TAGS.map((t) => ({
                updateOne: {
                    filter: { name: t.name, type: t.type },
                    update: { $setOnInsert: t },
                    upsert: true,
                },
            }))
        );
        console.log(`🌱 Auto-seeded ${DEFAULT_TAGS.length} ordered default Tags.`);
    }
}

module.exports = {
    DEFAULT_ROLES,
    DEFAULT_TAGS,
    DEFAULT_SURVEY_OPTIONS,
    ensureSystemDefaults,
};
