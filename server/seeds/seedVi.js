/**
 * Script nạp dữ liệu mẫu Tiếng Việt (Roles, Tags có thứ tự, Nguyên liệu chuẩn, Công thức & Admin mẫu).
 * An toàn chạy nhiều lần (idempotent): không ghi đè hay xóa tài khoản người dùng đang có.
 * Chạy: npm run seed:vi
 */
require('dotenv').config();
const mongoose = require('mongoose');
const Role = require('../models/Role');
const User = require('../models/User');
const Tag = require('../models/Tag');
const MasterIngredient = require('../models/MasterIngredients');
const Recipe = require('../models/Recipe');
const BcryptUtil = require('../utils/BcryptUtils');
const { DEFAULT_ROLES, DEFAULT_TAGS } = require('./systemDefaults');

const VI_INGREDIENTS = [
    {
        name: 'Ức gà',
        synonyms: ['ức gà phi lê', 'thịt ức gà', 'chicken breast'],
        categoryTag: 'Thịt & Gia cầm',
        nutritionPer100g: { calories: 165, protein: 31, carbs: 0, fat: 3.6, sodium: 74, sugars: 0 },
    },
    {
        name: 'Cá hồi',
        synonyms: ['cá hồi phi lê', 'salmon'],
        categoryTag: 'Hải sản',
        nutritionPer100g: { calories: 208, protein: 20, carbs: 0, fat: 13, sodium: 59, sugars: 0 },
    },
    {
        name: 'Bơ sáp',
        synonyms: ['quả bơ', 'bơ tươi', 'avocado'],
        categoryTag: 'Rau củ & Trái cây',
        nutritionPer100g: { calories: 160, protein: 2, carbs: 8.5, fat: 14.7, sodium: 7, sugars: 0.7 },
    },
    {
        name: 'Trứng gà',
        synonyms: ['trứng gà ta', 'egg'],
        categoryTag: 'Ngũ cốc, Trứng & Sữa',
        nutritionPer100g: { calories: 143, protein: 12.6, carbs: 0.7, fat: 9.5, sodium: 142, sugars: 0.4 },
    },
    {
        name: 'Bông cải xanh',
        synonyms: ['súp lơ xanh', 'broccoli'],
        categoryTag: 'Rau củ & Trái cây',
        nutritionPer100g: { calories: 34, protein: 2.8, carbs: 6.6, fat: 0.4, sodium: 33, sugars: 1.7 },
    },
    {
        name: 'Gạo lứt',
        synonyms: ['cơm gạo lứt', 'brown rice'],
        categoryTag: 'Ngũ cốc, Trứng & Sữa',
        nutritionPer100g: { calories: 123, protein: 2.7, carbs: 25.6, fat: 1.0, sodium: 4, sugars: 0.2 },
    },
    {
        name: 'Thịt bò nạc',
        synonyms: ['thịt thăn bò', 'thịt bò', 'lean beef'],
        categoryTag: 'Thịt & Gia cầm',
        nutritionPer100g: { calories: 180, protein: 26, carbs: 0, fat: 8, sodium: 65, sugars: 0 },
    },
    {
        name: 'Đậu hũ non',
        synonyms: ['đậu phụ non', 'đậu hũ', 'tofu'],
        categoryTag: 'Rau củ & Trái cây',
        nutritionPer100g: { calories: 61, protein: 6.5, carbs: 1.9, fat: 3.1, sodium: 9, sugars: 0.5 },
    },
    {
        name: 'Kim chi cải thảo',
        synonyms: ['kim chi', 'kimchi'],
        categoryTag: 'Rau củ & Trái cây',
        nutritionPer100g: { calories: 23, protein: 1.6, carbs: 4.1, fat: 0.2, sodium: 498, sugars: 1.1 },
    },
    {
        name: 'Mì Ý nguyên cám',
        synonyms: ['mì ý', 'spaghetti', 'whole wheat pasta'],
        categoryTag: 'Ngũ cốc, Trứng & Sữa',
        nutritionPer100g: { calories: 149, protein: 5.5, carbs: 30.2, fat: 0.9, sodium: 5, sugars: 0.8 },
    },
];

const VI_RECIPES = [
    {
        name: 'Cơm gạo lứt ức gà áp chảo mật ong',
        description: 'Bữa ăn Eat Clean giàu đạm, ít dầu mỡ, phù hợp cho người giảm cân và tập luyện.',
        source: 'User',
        image: 'https://placehold.co/800x600/568C4C/FFFFFF.png?text=Com+Gao+Lut+Uc+Ga',
        servings: 1,
        cookTimeMinutes: 25,
        difficulty: 'Dễ',
        status: 'Đã duyệt',
        chef_tips: 'Ướp ức gà với một chút gừng băm và áp chảo lửa vừa để thịt mềm mọng, không bị khô.',
        ingredients: [
            { name: 'Ức gà', quantity: 180, unit: 'g' },
            { name: 'Gạo lứt', quantity: 150, unit: 'g' },
            { name: 'Bông cải xanh', quantity: 120, unit: 'g' },
        ],
        steps: [
            { description: 'Nấu chín gạo lứt; bông cải xanh cắt miếng vừa ăn và hấp chín trong 4 phút.' },
            { description: 'Ướp ức gà với tỏi băm, tiêu, nước tương ít muối và chút mật ong trong 10 phút.' },
            { description: 'Áp chảo ức gà mỗi mặt 4-5 phút đến khi vàng đều rồi trình bày ra đĩa cùng cơm và rau.' },
        ],
        nutritionAnalysis: { calories: 495, protein: 46, carbs: 48, fat: 11, sodium: 320, sugars: 5 },
        mealTime: ['Bữa trưa', 'Bữa tối'],
        diets: ['Eat Clean', 'Giàu đạm (High-Protein)'],
        regions: ['Á - Âu'],
        dishtypes: ['Nướng / Áp chảo'],
    },
    {
        name: 'Cá hồi áp chảo sốt chanh & bông cải xanh',
        description: 'Giàu Omega-3 tự nhiên kết hợp rau xanh thanh nhẹ, thích hợp cho thực đơn Low-Carb và Keto.',
        source: 'User',
        image: 'https://placehold.co/800x600/D97706/FFFFFF.png?text=Ca+Hoi+Ap+Chao',
        servings: 1,
        cookTimeMinutes: 20,
        difficulty: 'Trung bình',
        status: 'Đã duyệt',
        chef_tips: 'Thấm thật khô da cá hồi bằng giấy bếp trước khi áp chảo để lớp da giòn rụm.',
        ingredients: [
            { name: 'Cá hồi', quantity: 180, unit: 'g' },
            { name: 'Bông cải xanh', quantity: 150, unit: 'g' },
        ],
        steps: [
            { description: 'Làm nóng chảo chống dính với ít dầu ô liu, đặt mặt da cá hồi xuống áp 4 phút.' },
            { description: 'Lật mặt cá, thêm nước cốt chanh tươi và tỏi đập dập, nấu thêm 3 phút.' },
            { description: 'Xào nhanh bông cải xanh với chút tỏi và dọn ăn nóng.' },
        ],
        nutritionAnalysis: { calories: 430, protein: 40, carbs: 10, fat: 25, sodium: 280, sugars: 2 },
        mealTime: ['Bữa tối'],
        diets: ['Keto', 'Low-Carb', 'Giàu đạm (High-Protein)'],
        regions: ['Á - Âu'],
        dishtypes: ['Nướng / Áp chảo'],
    },
    {
        name: 'Salad bơ sáp & trứng gà luộc lòng đào',
        description: 'Món ăn sáng nhanh gọn trong 10 phút với chất béo tốt từ bơ và protein từ trứng.',
        source: 'User',
        image: 'https://placehold.co/800x600/059669/FFFFFF.png?text=Salad+Bo+Trung',
        servings: 1,
        cookTimeMinutes: 10,
        difficulty: 'Dễ',
        status: 'Đã duyệt',
        chef_tips: 'Luộc trứng trong nước sôi đúng 6 phút 30 giây rồi ngâm nước đá để có lòng đào béo ngậy.',
        ingredients: [
            { name: 'Bơ sáp', quantity: 100, unit: 'g' },
            { name: 'Trứng gà', quantity: 120, unit: 'g' },
        ],
        steps: [
            { description: 'Luộc trứng gà 6-7 phút, ngâm nước lạnh cho dễ bóc vỏ rồi cắt làm tư.' },
            { description: 'Cắt bơ sáp thành lát vừa ăn, xếp cùng trứng và rắc thêm tiêu xay, mè rang.' },
        ],
        nutritionAnalysis: { calories: 335, protein: 17, carbs: 11, fat: 25, sodium: 210, sugars: 1 },
        mealTime: ['Bữa sáng', 'Ăn vặt'],
        diets: ['Eat Clean', 'Low-Carb', 'Keto'],
        regions: ['Á - Âu'],
        dishtypes: ['Trộn / Salad'],
    },
    {
        name: 'Thịt bò nạc xào bông cải xanh',
        description: 'Món xào quen thuộc trong mâm cơm Việt: thịt bò mềm ngọt quyện cùng bông cải xanh giòn tươi.',
        source: 'AI',
        image: 'https://placehold.co/800x600/B91C1C/FFFFFF.png?text=Bo+Xao+Bong+Cai',
        servings: 2,
        cookTimeMinutes: 20,
        difficulty: 'Dễ',
        status: 'Đã duyệt',
        chef_tips: 'Xào thịt bò trên lửa lớn trong 1-2 phút rồi trút ra ngay, cuối cùng mới đảo chung với bông cải.',
        ingredients: [
            { name: 'Thịt bò nạc', quantity: 220, unit: 'g' },
            { name: 'Bông cải xanh', quantity: 200, unit: 'g' },
        ],
        steps: [
            { description: 'Thái mỏng thịt bò ngang thớ, ướp dầu hào, tỏi băm và tiêu trong 10 phút.' },
            { description: 'Chần sơ bông cải xanh 1 phút rồi vớt ra giữ độ giòn.' },
            { description: 'Xào nhanh thịt bò trên lửa lớn rồi cho bông cải xanh vào đảo đều 1 phút, tắt bếp.' },
        ],
        nutritionAnalysis: { calories: 365, protein: 35, carbs: 14, fat: 18, sodium: 450, sugars: 3 },
        mealTime: ['Bữa trưa', 'Bữa tối'],
        diets: ['Ăn mặn (Bình thường)', 'Giàu đạm (High-Protein)', 'Low-Carb'],
        regions: ['Miền Bắc', 'Miền Nam'],
        dishtypes: ['Xào / Rim'],
    },
    {
        name: 'Đậu hũ non sốt nấm thanh đạm',
        description: 'Món chay mềm mịn, ít calo, dịu nhẹ cho dạ dày và phù hợp cả cho người ăn thuần chay.',
        source: 'User',
        image: 'https://placehold.co/800x600/0EA5E9/FFFFFF.png?text=Dau+Hu+Sot+Nam',
        servings: 2,
        cookTimeMinutes: 15,
        difficulty: 'Dễ',
        status: 'Đã duyệt',
        chef_tips: 'Hấp nóng đậu hũ non trước khi rưới sốt để đậu giữ nguyên khối đẹp mắt không bị nát.',
        ingredients: [
            { name: 'Đậu hũ non', quantity: 300, unit: 'g' },
            { name: 'Bông cải xanh', quantity: 100, unit: 'g' },
        ],
        steps: [
            { description: 'Cắt đậu hũ non thành khối vuông vừa ăn và hấp cách thủy khoảng 5 phút.' },
            { description: 'Nấu sốt nước tương chay, dầu hào chay cùng ít bột năng tạo độ sánh nhẹ.' },
            { description: 'Xếp bông cải xanh luộc quanh đĩa và rưới phần sốt ấm lên mặt đậu hũ.' },
        ],
        nutritionAnalysis: { calories: 225, protein: 21, carbs: 14, fat: 10, sodium: 380, sugars: 2 },
        mealTime: ['Bữa trưa', 'Bữa tối'],
        diets: ['Ăn chay (Vegetarian)', 'Ăn thuần chay (Vegan)', 'Eat Clean'],
        regions: ['Miền Trung', 'Miền Nam'],
        dishtypes: ['Luộc / Hấp'],
    },
    {
        name: 'Trứng hấp bông cải xanh kiểu Nhật',
        description: 'Món hấp mềm mịn ít béo, dễ tiêu hóa cho bữa sáng hoặc bữa tối nhẹ bụng.',
        source: 'User',
        image: 'https://placehold.co/800x600/7C3AED/FFFFFF.png?text=Trung+Hap+Bong+Cai',
        servings: 1,
        cookTimeMinutes: 15,
        difficulty: 'Dễ',
        status: 'Đã duyệt',
        chef_tips: 'Lọc hỗn hợp trứng qua rây trước khi hấp giúp bề mặt trứng mịn mượt như pudding.',
        ingredients: [
            { name: 'Trứng gà', quantity: 120, unit: 'g' },
            { name: 'Bông cải xanh', quantity: 80, unit: 'g' },
        ],
        steps: [
            { description: 'Đánh tan trứng gà với 120ml nước ấm và chút nước tương, lọc qua rây.' },
            { description: 'Cho bông cải xanh cắt nhỏ vào chén, đổ hỗn hợp trứng và hấp nhỏ lửa 10 phút.' },
        ],
        nutritionAnalysis: { calories: 205, protein: 18, carbs: 7, fat: 12, sodium: 240, sugars: 2 },
        mealTime: ['Bữa sáng', 'Bữa tối'],
        diets: ['Eat Clean', 'Low-Carb'],
        regions: ['Nhật Bản'],
        dishtypes: ['Luộc / Hấp'],
    },
    {
        name: 'Canh kim chi đậu hũ non chuẩn vị Hàn',
        description: 'Món canh chua cay ấm bụng kiểu Hàn Quốc giàu đạm nhẹ, dễ nấu trong 20 phút.',
        source: 'User',
        image: 'https://placehold.co/800x600/DC2626/FFFFFF.png?text=Canh+Kim+Chi+Han+Quoc',
        servings: 2,
        cookTimeMinutes: 20,
        difficulty: 'Dễ',
        status: 'Đã duyệt',
        chef_tips: 'Xào sơ kim chi với chút tỏi trước khi đổ nước dùng giúp nước canh dậy mùi thơm đậm đà hơn.',
        ingredients: [
            { name: 'Kim chi cải thảo', quantity: 200, unit: 'g' },
            { name: 'Đậu hũ non', quantity: 250, unit: 'g' },
            { name: 'Trứng gà', quantity: 60, unit: 'g' },
        ],
        steps: [
            { description: 'Xào thơm kim chi cải thảo cùng ít nước cốt kim chi trong 3 phút.' },
            { description: 'Đổ 500ml nước sôi vào nồi, nấu sôi 7 phút rồi cho đậu hũ non cắt miếng vào.' },
            { description: 'Đập trứng gà vào trước khi tắt bếp 1 phút và rắc hành lá.' },
        ],
        nutritionAnalysis: { calories: 215, protein: 16, carbs: 12, fat: 11, sodium: 620, sugars: 4 },
        mealTime: ['Bữa trưa', 'Bữa tối'],
        diets: ['Eat Clean', 'Low-Carb'],
        regions: ['Hàn Quốc'],
        dishtypes: ['Canh / Súp'],
    },
    {
        name: 'Cá hồi sốt Teriyaki kiểu Nhật',
        description: 'Cá hồi áp chảo phủ lớp sốt Teriyaki mặn ngọt thanh dịu kiểu Nhật Bản.',
        source: 'User',
        image: 'https://placehold.co/800x600/EA580C/FFFFFF.png?text=Ca+Hoi+Teriyaki+Nhat',
        servings: 1,
        cookTimeMinutes: 18,
        difficulty: 'Trung bình',
        status: 'Đã duyệt',
        chef_tips: 'Hạ nhỏ lửa khi rưới sốt Teriyaki để sốt sánh bóng mượt mà không bị khét đường.',
        ingredients: [
            { name: 'Cá hồi', quantity: 180, unit: 'g' },
            { name: 'Bông cải xanh', quantity: 120, unit: 'g' },
            { name: 'Gạo lứt', quantity: 120, unit: 'g' },
        ],
        steps: [
            { description: 'Áp chảo cá hồi mỗi mặt 3-4 phút đến khi chín vàng đều.' },
            { description: 'Pha nước tương Nhật, gừng băm, chút mật ong rồi rưới lên cá rim lửa nhỏ 2 phút.' },
            { description: 'Dọn kèm cơm gạo lứt nóng và bông cải xanh hấp.' },
        ],
        nutritionAnalysis: { calories: 510, protein: 41, carbs: 36, fat: 22, sodium: 430, sugars: 6 },
        mealTime: ['Bữa trưa', 'Bữa tối'],
        diets: ['Giàu đạm (High-Protein)', 'Eat Clean'],
        regions: ['Nhật Bản'],
        dishtypes: ['Nướng / Áp chảo'],
    },
    {
        name: 'Gỏi thịt bò cay thanh kiểu Thái',
        description: 'Thịt bò áp chảo tái mềm trộn nước mắm chanh ớt thơm nồng chuẩn phong vị Thái Lan.',
        source: 'AI',
        image: 'https://placehold.co/800x600/16A34A/FFFFFF.png?text=Goi+Bo+Thai+Lan',
        servings: 2,
        cookTimeMinutes: 20,
        difficulty: 'Dễ',
        status: 'Đã duyệt',
        chef_tips: 'Trộn nước sốt ngay trước khi ăn để rau giữ được độ giòn và không ra nước.',
        ingredients: [
            { name: 'Thịt bò nạc', quantity: 200, unit: 'g' },
            { name: 'Bơ sáp', quantity: 80, unit: 'g' },
        ],
        steps: [
            { description: 'Áp chảo thịt bò vừa chín tới rồi thái lát mỏng.' },
            { description: 'Pha nước cốt chanh, tỏi ớt băm và chút nước mắm; trộn cùng thịt bò và lát bơ tươi.' },
        ],
        nutritionAnalysis: { calories: 340, protein: 28, carbs: 8, fat: 22, sodium: 410, sugars: 2 },
        mealTime: ['Bữa trưa', 'Bữa tối'],
        diets: ['Low-Carb', 'Keto', 'Giàu đạm (High-Protein)'],
        regions: ['Thái Lan'],
        dishtypes: ['Trộn / Salad'],
    },
    {
        name: 'Mì Ý nguyên cám sốt bò bằm kiểu Địa Trung Hải',
        description: 'Mì Ý nguyên cám dai nhẹ kết hợp thịt bò bằm và rau xanh giàu năng lượng cho cả ngày.',
        source: 'User',
        image: 'https://placehold.co/800x600/B45309/FFFFFF.png?text=Mi+Y+Bo+Bam',
        servings: 2,
        cookTimeMinutes: 25,
        difficulty: 'Trung bình',
        status: 'Đã duyệt',
        chef_tips: 'Giữ lại 2 muỗng nước luộc mì pha vào sốt giúp sợi mì bóng mượt và quyện vị hơn.',
        ingredients: [
            { name: 'Mì Ý nguyên cám', quantity: 160, unit: 'g' },
            { name: 'Thịt bò nạc', quantity: 200, unit: 'g' },
            { name: 'Bông cải xanh', quantity: 100, unit: 'g' },
        ],
        steps: [
            { description: 'Luộc mì Ý nguyên cám theo hướng dẫn gói khoảng 8-9 phút rồi vớt ráo.' },
            { description: 'Xào thơm thịt bò bằm với tỏi, cà chua nghiền và bông cải xanh thái nhỏ.' },
            { description: 'Trộn mì vào chảo sốt đảo đều 2 phút với ít dầu ô liu và tiêu đen.' },
        ],
        nutritionAnalysis: { calories: 480, protein: 34, carbs: 56, fat: 13, sodium: 390, sugars: 5 },
        mealTime: ['Bữa trưa', 'Bữa tối'],
        diets: ['Ăn mặn (Bình thường)', 'Giàu đạm (High-Protein)'],
        regions: ['Ý / Địa Trung Hải', 'Âu - Mỹ'],
        dishtypes: ['Xào / Rim'],
    },
    {
        name: 'Ức gà xào thanh nhẹ kiểu Trung Hoa',
        description: 'Ức gà thái hạt lựu xào nhanh lửa lớn cùng bông cải xanh, ít tinh bột và đậm hương gừng tỏi.',
        source: 'User',
        image: 'https://placehold.co/800x600/991B1B/FFFFFF.png?text=Uc+Ga+Kieu+Trung+Hoa',
        servings: 2,
        cookTimeMinutes: 18,
        difficulty: 'Dễ',
        status: 'Đã duyệt',
        chef_tips: 'Áo một lớp mỏng bột bắp lên ức gà trước khi xào giúp thịt giữ ẩm và cực kỳ mềm.',
        ingredients: [
            { name: 'Ức gà', quantity: 240, unit: 'g' },
            { name: 'Bông cải xanh', quantity: 180, unit: 'g' },
        ],
        steps: [
            { description: 'Cắt ức gà miếng vừa ăn, ướp với xì dầu, gừng băm và dầu mè 10 phút.' },
            { description: 'Xào nhanh ức gà 3 phút rồi cho bông cải xanh vào đảo thêm 2 phút trên lửa lớn.' },
        ],
        nutritionAnalysis: { calories: 310, protein: 42, carbs: 11, fat: 9, sodium: 420, sugars: 2 },
        mealTime: ['Bữa trưa', 'Bữa tối'],
        diets: ['Low-Carb', 'Eat Clean', 'Giàu đạm (High-Protein)'],
        regions: ['Trung Hoa'],
        dishtypes: ['Xào / Rim'],
    },
];

async function runSeed() {
    const uri =
        process.env.MONGODB_URI ||
        `mongodb+srv://${process.env.DB_USER}:${process.env.DB_PASS}@${process.env.DB_SERVER}/${process.env.DB_DATABASE}`;

    await mongoose.connect(uri);

    // 1. Roles
    for (const role of DEFAULT_ROLES) {
        await Role.findByIdAndUpdate(role._id, role, { upsert: true, new: true });
    }

    // 2. Tags (cập nhật cả order để đảm bảo đúng thứ tự hiển thị)
    const tagMap = {};
    for (const tag of DEFAULT_TAGS) {
        const doc = await Tag.findOneAndUpdate(
            { name: tag.name, type: tag.type },
            { $set: { order: tag.order }, $setOnInsert: { name: tag.name, type: tag.type } },
            { upsert: true, new: true }
        );
        tagMap[tag.name] = doc._id;
    }

    // 3. Tài khoản Admin / Chef mẫu tiếng Việt (không đụng tài khoản user sẵn có)
    const adminPassword = process.env.DEMO_ADMIN_PASSWORD || 'Admin@123456';
    const userPassword = process.env.DEMO_USER_PASSWORD || 'User@123456';

    const seedUsers = [
        {
            username: 'Admin Cooking',
            email: 'admin.vi@cookingrecipes.vn',
            phone: '0900000101',
            password: await BcryptUtil.hash(adminPassword),
            role: 1,
            isVerified: true,
            isSurveyDone: true,
        },
        {
            username: 'Bếp Trưởng Việt',
            email: 'chef.vi@cookingrecipes.vn',
            phone: '0900000102',
            password: await BcryptUtil.hash(userPassword),
            role: 3,
            isVerified: true,
            isSurveyDone: true,
        },
    ];

    let authorId = null;
    for (const u of seedUsers) {
        let doc = await User.findOne({ email: u.email });
        if (!doc) {
            doc = await User.create(u);
        }
        if (u.email === 'chef.vi@cookingrecipes.vn') {
            authorId = doc._id;
        }
    }

    // 4. MasterIngredients
    const ingredientMap = {};
    for (const ing of VI_INGREDIENTS) {
        const doc = await MasterIngredient.findOneAndUpdate(
            { name: ing.name },
            {
                $setOnInsert: {
                    name: ing.name,
                    synonyms: ing.synonyms,
                    nutritionPer100g: ing.nutritionPer100g,
                    tag: tagMap[ing.categoryTag] || undefined,
                },
            },
            { upsert: true, new: true }
        );
        ingredientMap[ing.name] = doc._id;
    }

    // 5. Recipes & Backfill ảnh PNG + searchNormalized cho món đã seed
    let addedRecipes = 0;
    let updatedRecipes = 0;
    for (const r of VI_RECIPES) {
        const exists = await Recipe.findOne({ name: r.name });
        if (exists) {
            let needsSave = false;
            if (!exists.image || (exists.image.includes('placehold.co/') && !exists.image.includes('.png'))) {
                exists.image = r.image;
                needsSave = true;
            }
            if (!exists.nameNormalized || !exists.searchNormalized) {
                needsSave = true;
            }
            if (needsSave) {
                await exists.save();
                updatedRecipes++;
            }
            continue;
        }

        await Recipe.create({
            name: r.name,
            description: r.description,
            author: authorId,
            source: r.source,
            image: r.image,
            servings: r.servings,
            cookTimeMinutes: r.cookTimeMinutes,
            difficulty: r.difficulty,
            status: r.status,
            chef_tips: r.chef_tips,
            ingredients: r.ingredients.map((item) => ({
                name: item.name,
                quantity: item.quantity,
                unit: item.unit,
                masterIngredient: ingredientMap[item.name],
            })),
            search_ingredients: r.ingredients.map((item) => item.name.toLowerCase()),
            steps: r.steps,
            nutritionAnalysis: r.nutritionAnalysis,
            mealTimeTags: (r.mealTime || []).map((t) => tagMap[t]).filter(Boolean),
            dietTags: (r.diets || []).map((t) => tagMap[t]).filter(Boolean),
            regionTags: (r.regions || []).map((t) => tagMap[t]).filter(Boolean),
            dishtypeTags: (r.dishtypes || []).map((t) => tagMap[t]).filter(Boolean),
        });
        addedRecipes++;
    }

    console.log('✅ Vietnamese Seed Completed:');
    console.log(`   - Roles: ${DEFAULT_ROLES.length}`);
    console.log(`   - Tags (ordered): ${DEFAULT_TAGS.length}`);
    console.log(`   - MasterIngredients: ${Object.keys(ingredientMap).length}`);
    console.log(`   - Recipes added: ${addedRecipes}, updated: ${updatedRecipes} (templates: ${VI_RECIPES.length})`);

    await mongoose.disconnect();
}

if (require.main === module) {
    runSeed().catch(async (err) => {
        console.error('❌ Seed VI failed:', err);
        await mongoose.disconnect().catch(() => {});
        process.exit(1);
    });
}

module.exports = { VI_INGREDIENTS, VI_RECIPES, runSeed };
