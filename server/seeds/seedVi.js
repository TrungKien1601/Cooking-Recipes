/**
 * Script nạp dữ liệu món ăn Việt Nam (Roles, Tags chuẩn Việt Nam, Nguyên liệu chuẩn, 16 Công thức Việt Nam với ảnh thật Wikimedia Commons).
 * An toàn chạy nhiều lần (idempotent): không tạo tài khoản Admin mật khẩu yếu, không ghi đè hay xóa tài khoản người dùng đang có.
 * Chạy: npm run seed:vi
 */
require('dotenv').config();
const crypto = require('crypto');
const mongoose = require('mongoose');
const Role = require('../models/Role');
const User = require('../models/User');
const Tag = require('../models/Tag');
const MasterIngredient = require('../models/MasterIngredients');
const Recipe = require('../models/Recipe');
const BcryptUtil = require('../utils/BcryptUtils');
const { DEFAULT_ROLES, DEFAULT_TAGS } = require('./systemDefaults');

const VI_INGREDIENTS = [
    { name: 'Thịt bò', synonyms: ['thịt thăn bò', 'thịt bò nạm', 'bò tái', 'beef'], categoryTag: 'Thịt & Gia cầm', nutritionPer100g: { calories: 180, protein: 26, carbs: 0, fat: 8, sodium: 65, sugars: 0 } },
    { name: 'Thịt ba chỉ heo', synonyms: ['ba rọi', 'thịt heo', 'pork belly'], categoryTag: 'Thịt & Gia cầm', nutritionPer100g: { calories: 290, protein: 16, carbs: 0, fat: 25, sodium: 58, sugars: 0 } },
    { name: 'Sườn cốt lết heo', synonyms: ['sườn heo', 'pork chop'], categoryTag: 'Thịt & Gia cầm', nutritionPer100g: { calories: 242, protein: 24, carbs: 0, fat: 15, sodium: 60, sugars: 0 } },
    { name: 'Thịt gà', synonyms: ['gà ta', 'đùi gà', 'ức gà', 'chicken'], categoryTag: 'Thịt & Gia cầm', nutritionPer100g: { calories: 175, protein: 27, carbs: 0, fat: 7, sodium: 70, sugars: 0 } },
    { name: 'Tôm tươi', synonyms: ['tôm sú', 'tôm đất', 'shrimp'], categoryTag: 'Hải sản', nutritionPer100g: { calories: 99, protein: 24, carbs: 0.2, fat: 0.3, sodium: 111, sugars: 0 } },
    { name: 'Cá lóc', synonyms: ['cá quả', 'cá chuối', 'snakehead fish'], categoryTag: 'Hải sản', nutritionPer100g: { calories: 118, protein: 22, carbs: 0, fat: 3, sodium: 55, sugars: 0 } },
    { name: 'Trứng gà', synonyms: ['trứng gà ta', 'egg'], categoryTag: 'Ngũ cốc, Trứng & Sữa', nutritionPer100g: { calories: 143, protein: 12.6, carbs: 0.7, fat: 9.5, sodium: 142, sugars: 0.4 } },
    { name: 'Bánh phở tươi', synonyms: ['bánh phở', 'rice noodles'], categoryTag: 'Đồ khô & Ngũ cốc', nutritionPer100g: { calories: 109, protein: 1.8, carbs: 24.5, fat: 0.2, sodium: 19, sugars: 0 } },
    { name: 'Bún tươi', synonyms: ['bún gạo', 'vermicelli'], categoryTag: 'Đồ khô & Ngũ cốc', nutritionPer100g: { calories: 110, protein: 1.7, carbs: 25, fat: 0.2, sodium: 10, sugars: 0 } },
    { name: 'Gạo tấm', synonyms: ['gạo tẻ', 'cơm trắng', 'broken rice'], categoryTag: 'Đồ khô & Ngũ cốc', nutritionPer100g: { calories: 130, protein: 2.7, carbs: 28.2, fat: 0.3, sodium: 1, sugars: 0.1 } },
    { name: 'Gạo nếp', synonyms: ['nếp cái hoa vàng', 'glutinous rice'], categoryTag: 'Đồ khô & Ngũ cốc', nutritionPer100g: { calories: 116, protein: 2.4, carbs: 25.1, fat: 0.2, sodium: 2, sugars: 0.1 } },
    { name: 'Đậu hũ', synonyms: ['đậu phụ', 'đậu hũ non', 'tofu'], categoryTag: 'Rau củ & Trái cây', nutritionPer100g: { calories: 76, protein: 8, carbs: 1.9, fat: 4.8, sodium: 7, sugars: 0.6 } },
    { name: 'Cà chua', synonyms: ['cà chua chín', 'tomato'], categoryTag: 'Rau củ & Trái cây', nutritionPer100g: { calories: 18, protein: 0.9, carbs: 3.9, fat: 0.2, sodium: 5, sugars: 2.6 } },
    { name: 'Thơm (dứa)', synonyms: ['dứa', 'khóm', 'pineapple'], categoryTag: 'Rau củ & Trái cây', nutritionPer100g: { calories: 50, protein: 0.5, carbs: 13.1, fat: 0.1, sodium: 1, sugars: 9.9 } },
    { name: 'Giá đỗ', synonyms: ['giá sống', 'bean sprouts'], categoryTag: 'Rau củ & Trái cây', nutritionPer100g: { calories: 31, protein: 3, carbs: 5.9, fat: 0.2, sodium: 6, sugars: 4.1 } },
    { name: 'Bánh tráng', synonyms: ['bánh đa nem', 'rice paper'], categoryTag: 'Đồ khô & Ngũ cốc', nutritionPer100g: { calories: 330, protein: 4.5, carbs: 77, fat: 0.4, sodium: 60, sugars: 0 } },
    { name: 'Bột gạo', synonyms: ['bột bánh xèo', 'rice flour'], categoryTag: 'Đồ khô & Ngũ cốc', nutritionPer100g: { calories: 366, protein: 6, carbs: 80, fat: 1.4, sodium: 0, sugars: 0.1 } },
    { name: 'Nước mắm', synonyms: ['mắm ngon', 'fish sauce'], categoryTag: 'Gia vị & Thảo mộc', nutritionPer100g: { calories: 35, protein: 5, carbs: 3.6, fat: 0, sodium: 7850, sugars: 0 } },
    { name: 'Sả & hành tỏi', synonyms: ['sả cây', 'hành tím', 'tỏi băm', 'lemongrass'], categoryTag: 'Gia vị & Thảo mộc', nutritionPer100g: { calories: 99, protein: 1.8, carbs: 25, fat: 0.5, sodium: 6, sugars: 0 } },
    { name: 'Rau sống tổng hợp', synonyms: ['xà lách', 'rau thơm', 'húng quế', 'ngò gai', 'fresh herbs'], categoryTag: 'Rau củ & Trái cây', nutritionPer100g: { calories: 18, protein: 1.4, carbs: 3.2, fat: 0.2, sodium: 20, sugars: 0.8 } },
];

const VI_RECIPES = [
    {
        name: 'Phở bò tái chín Hà Nội',
        description: 'Nước dùng xương bò trong ngọt, thơm hương quế hồi thảo quả, bánh phở mềm mượt đúng điệu Phở Bắc.',
        source: 'User',
        image: 'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/99/Ph%E1%BB%9F_b%C3%B2%2C_C%E1%BA%A7u_Gi%E1%BA%A5y%2C_H%C3%A0_N%E1%BB%99i.jpg/960px-Ph%E1%BB%9F_b%C3%B2%2C_C%E1%BA%A7u_Gi%E1%BA%A5y%2C_H%C3%A0_N%E1%BB%99i.jpg',
        video: 'https://www.youtube.com/watch?v=c9GfHgMk1ac',
        servings: 2,
        cookTimeMinutes: 60,
        difficulty: 'Khó',
        status: 'Đã duyệt',
        chef_tips: 'Nướng thơm gừng và hành tím trước khi cho vào nồi hầm giúp nước dùng trong và dậy mùi đặc trưng.',
        ingredients: [
            { name: 'Thịt bò', quantity: 250, unit: 'g' },
            { name: 'Bánh phở tươi', quantity: 350, unit: 'g' },
            { name: 'Sả & hành tỏi', quantity: 50, unit: 'g' },
            { name: 'Nước mắm', quantity: 30, unit: 'ml' },
        ],
        steps: [
            { description: 'Chần xương bò với nước sôi 5 phút rồi rửa sạch để nước dùng trong không bị đục.' },
            { description: 'Hầm xương cùng hành tím, gừng nướng, quế hồi thảo quả lửa nhỏ trong 45-60 phút, nêm nước mắm.' },
            { description: 'Trụng bánh phở, xếp thịt bò thái mỏng lên trên và chan nước dùng thật sôi.' },
        ],
        nutritionAnalysis: { calories: 470, protein: 32, carbs: 58, fat: 11, sodium: 920, sugars: 4 },
        mealTime: ['Bữa sáng', 'Bữa trưa'],
        diets: ['Ăn mặn (Bình thường)', 'Giàu đạm (High-Protein)'],
        regions: ['Miền Bắc', 'Món nước (Phở, Bún, Mì)'],
        dishtypes: ['Canh / Súp'],
    },
    {
        name: 'Bún chả Hà Nội',
        description: 'Chả miếng và chả băm nướng than thơm lừng ngâm trong bát nước mắm chua ngọt đu đủ xanh.',
        source: 'User',
        image: 'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/8b/B%C3%BAn_ch%E1%BA%A3_Th%E1%BB%A5y_Khu%C3%AA.jpg/960px-B%C3%BAn_ch%E1%BA%A3_Th%E1%BB%A5y_Khu%C3%AA.jpg',
        video: 'https://www.youtube.com/watch?v=SQ1j8WkOUZM',
        servings: 2,
        cookTimeMinutes: 35,
        difficulty: 'Trung bình',
        status: 'Đã duyệt',
        chef_tips: 'Nướng thịt bằng nồi chiên không dầu ở 190°C mỗi mặt 7 phút vẫn giữ được màu vàng đẹp và ít khói.',
        ingredients: [
            { name: 'Thịt ba chỉ heo', quantity: 300, unit: 'g' },
            { name: 'Bún tươi', quantity: 350, unit: 'g' },
            { name: 'Rau sống tổng hợp', quantity: 150, unit: 'g' },
            { name: 'Nước mắm', quantity: 40, unit: 'ml' },
        ],
        steps: [
            { description: 'Ướp thịt ba chỉ thái mỏng với hành tỏi băm, nước mắm, tiêu và chút mật ong 20 phút.' },
            { description: 'Nướng vàng xém hai mặt thịt trên vỉ than hoặc nồi chiên không dầu.' },
            { description: 'Pha nước mắm chua ngọt ấm với đu đủ cà rốt giòn, ăn kèm bún và rau sống.' },
        ],
        nutritionAnalysis: { calories: 560, protein: 26, carbs: 56, fat: 25, sodium: 880, sugars: 9 },
        mealTime: ['Bữa trưa', 'Bữa tối'],
        diets: ['Ăn mặn (Bình thường)'],
        regions: ['Miền Bắc', 'Món nước (Phở, Bún, Mì)'],
        dishtypes: ['Nướng / Áp chảo'],
    },
    {
        name: 'Bún đậu mắm tôm',
        description: 'Mẹt bún lá, đậu hũ chiên giòn ngoài mềm trong, thịt luộc ăn cùng mắm tôm đánh bông thơm nức.',
        source: 'User',
        image: 'https://upload.wikimedia.org/wikipedia/commons/1/11/B%C3%BAn_%C4%91%E1%BA%ADu_m%E1%BA%AFm_t%C3%B4m_%282019%29.jpg',
        video: 'https://www.youtube.com/watch?v=j3Fyrf7SZJ0',
        servings: 2,
        cookTimeMinutes: 30,
        difficulty: 'Dễ',
        status: 'Đã duyệt',
        chef_tips: 'Cho một thìa dầu nóng vào bát mắm tôm cùng nước cốt tắc và ớt rồi đánh bông để dậy mùi và đỡ mặn gắt.',
        ingredients: [
            { name: 'Đậu hũ', quantity: 300, unit: 'g' },
            { name: 'Thịt ba chỉ heo', quantity: 250, unit: 'g' },
            { name: 'Bún tươi', quantity: 350, unit: 'g' },
            { name: 'Rau sống tổng hợp', quantity: 150, unit: 'g' },
        ],
        steps: [
            { description: 'Luộc chín thịt ba chỉ với gừng và hành tím, vớt ra ngâm nước lạnh rồi thái lát mỏng.' },
            { description: 'Cắt đậu hũ miếng vuông, chiên ngập dầu (hoặc nồi chiên không dầu) cho vàng giòn.' },
            { description: 'Pha mắm tôm với đường, tắc, ớt và dầu nóng; xếp bún lá, rau kinh giới, đậu và thịt lên mẹt.' },
        ],
        nutritionAnalysis: { calories: 590, protein: 28, carbs: 52, fat: 30, sodium: 950, sugars: 5 },
        mealTime: ['Bữa trưa'],
        diets: ['Ăn mặn (Bình thường)'],
        regions: ['Miền Bắc'],
        dishtypes: ['Xào / Rim'],
    },
    {
        name: 'Chả cá Lã Vọng',
        description: 'Đặc sản Hà Nội với cá lóc ướp nghệ mẻ nướng thơm, đảo nóng cùng thì là và hành lá trên chảo.',
        source: 'User',
        image: 'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/b7/Ch%E1%BA%A3_c%C3%A1_L%C3%A3_V%E1%BB%8Dng_H%C3%A0_N%E1%BB%99i_th%C3%A1ng_2_n%C4%83m_2018_%281%29.jpg/960px-Ch%E1%BA%A3_c%C3%A1_L%C3%A3_V%E1%BB%8Dng_H%C3%A0_N%E1%BB%99i_th%C3%A1ng_2_n%C4%83m_2018_%281%29.jpg',
        video: 'https://www.youtube.com/watch?v=xCpBaqcfMJg',
        servings: 2,
        cookTimeMinutes: 35,
        difficulty: 'Trung bình',
        status: 'Đã duyệt',
        chef_tips: 'Thái miếng cá vừa dày để khi áp chảo với nghệ và thì là không bị nát.',
        ingredients: [
            { name: 'Cá lóc', quantity: 400, unit: 'g' },
            { name: 'Bún tươi', quantity: 300, unit: 'g' },
            { name: 'Rau sống tổng hợp', quantity: 150, unit: 'g' },
            { name: 'Sả & hành tỏi', quantity: 40, unit: 'g' },
        ],
        steps: [
            { description: 'Phi lê cá lóc cắt miếng vuông, ướp bột nghệ, riềng xay, chút nước mắm trong 20 phút.' },
            { description: 'Nướng sơ cá đến khi vàng xém cạnh.' },
            { description: 'Đảo nóng cá cùng thì là, hành lá chẻ trên chảo ít dầu, ăn kèm bún và lạc rang.' },
        ],
        nutritionAnalysis: { calories: 420, protein: 34, carbs: 42, fat: 12, sodium: 540, sugars: 3 },
        mealTime: ['Bữa trưa', 'Bữa tối'],
        diets: ['Ăn mặn (Bình thường)', 'Giàu đạm (High-Protein)'],
        regions: ['Miền Bắc'],
        dishtypes: ['Nướng / Áp chảo'],
    },
    {
        name: 'Bánh cuốn nóng Thanh Trì',
        description: 'Lớp bánh tráng mỏng mịn nhân thịt nấm mèo băm, rắc hành phi giòn tan kèm nước mắm pha thanh.',
        source: 'User',
        image: 'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/b2/B%C3%A1nh_cu%E1%BB%91n_Thanh_Tr%C3%AC.jpg/960px-B%C3%A1nh_cu%E1%BB%91n_Thanh_Tr%C3%AC.jpg',
        video: 'https://www.youtube.com/watch?v=s1yGlBD_Z_w',
        servings: 2,
        cookTimeMinutes: 30,
        difficulty: 'Trung bình',
        status: 'Đã duyệt',
        chef_tips: 'Có thể dùng chảo chống dính lửa nhỏ thoa dầu mỏng nếu không có nồi hơi chuyên dụng.',
        ingredients: [
            { name: 'Bột gạo', quantity: 200, unit: 'g' },
            { name: 'Thịt ba chỉ heo', quantity: 150, unit: 'g' },
            { name: 'Nước mắm', quantity: 30, unit: 'ml' },
            { name: 'Rau sống tổng hợp', quantity: 100, unit: 'g' },
        ],
        steps: [
            { description: 'Pha bột gạo với nước ấm và chút dầu ăn, để nghỉ 15 phút cho bột nở mịn.' },
            { description: 'Xào thơm thịt băm với hành tím, tiêu và nấm mèo băm nhỏ.' },
            { description: 'Tráng mỏng từng lớp bánh trên chảo kín nắp 45 giây, cuốn nhân rồi rắc hành phi.' },
        ],
        nutritionAnalysis: { calories: 380, protein: 16, carbs: 56, fat: 10, sodium: 610, sugars: 4 },
        mealTime: ['Bữa sáng'],
        diets: ['Ăn mặn (Bình thường)'],
        regions: ['Miền Bắc', 'Cơm nhà dân dã'],
        dishtypes: ['Luộc / Hấp'],
    },
    {
        name: 'Bún bò Huế',
        description: 'Nước dùng cay nồng hương sả và mắm ruốc đặc trưng Cố đô, đậm đà từng sợi bún to và lát thịt bò.',
        source: 'User',
        image: 'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/00/Bun-Bo-Hue-from-Huong-Giang-2011.jpg/960px-Bun-Bo-Hue-from-Huong-Giang-2011.jpg',
        video: 'https://www.youtube.com/watch?v=NLFHPffJvaA',
        servings: 2,
        cookTimeMinutes: 60,
        difficulty: 'Khó',
        status: 'Đã duyệt',
        chef_tips: 'Hòa tan mắm ruốc trong nước lạnh rồi lắng lấy phần nước trong trên cùng cho nồi nước dùng thơm thanh.',
        ingredients: [
            { name: 'Thịt bò', quantity: 250, unit: 'g' },
            { name: 'Bún tươi', quantity: 350, unit: 'g' },
            { name: 'Sả & hành tỏi', quantity: 60, unit: 'g' },
            { name: 'Rau sống tổng hợp', quantity: 150, unit: 'g' },
        ],
        steps: [
            { description: 'Đập dập sả cây nấu cùng xương và bắp bò đến khi thịt mềm vừa.' },
            { description: 'Xào dầu điều với sả băm và ớt bột rồi trút vào nồi nước dùng cùng nước mắm ruốc lắng trong.' },
            { description: 'Trụng bún to, xếp thịt bò thái lát, hành tây và chan nước dùng nóng hổi.' },
        ],
        nutritionAnalysis: { calories: 510, protein: 30, carbs: 60, fat: 16, sodium: 980, sugars: 4 },
        mealTime: ['Bữa sáng', 'Bữa trưa'],
        diets: ['Ăn mặn (Bình thường)'],
        regions: ['Miền Trung', 'Món nước (Phở, Bún, Mì)'],
        dishtypes: ['Canh / Súp'],
    },
    {
        name: 'Mì Quảng gà',
        description: 'Sợi mì Quảng vàng óng chan xâm xấp nước nhân gà um nghệ thấm vị, ăn kèm rau sống và bánh tráng nướng.',
        source: 'User',
        image: 'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/df/Mi_Quang_1A_Danang.jpg/960px-Mi_Quang_1A_Danang.jpg',
        video: 'https://www.youtube.com/watch?v=U_imPk3p2ok',
        servings: 2,
        cookTimeMinutes: 35,
        difficulty: 'Trung bình',
        status: 'Đã duyệt',
        chef_tips: 'Mì Quảng đúng chuẩn chỉ chan xâm xấp nước nhân đậm đà chứ không ngập nước như phở.',
        ingredients: [
            { name: 'Thịt gà', quantity: 350, unit: 'g' },
            { name: 'Bánh phở tươi', quantity: 300, unit: 'g' },
            { name: 'Sả & hành tỏi', quantity: 40, unit: 'g' },
            { name: 'Rau sống tổng hợp', quantity: 150, unit: 'g' },
        ],
        steps: [
            { description: 'Chặt gà miếng vừa ăn, ướp nghệ, hành tỏi băm, nước mắm và tiêu 15 phút.' },
            { description: 'Xào săn gà trên lửa vừa, thêm ít nước dùng nấu liu riu đến khi gà chín mềm và sốt sệt nhẹ.' },
            { description: 'Xếp mì ra tô, múc nhân gà chan xâm xấp, rắc đậu phộng rang và rau sống.' },
        ],
        nutritionAnalysis: { calories: 485, protein: 34, carbs: 54, fat: 14, sodium: 720, sugars: 4 },
        mealTime: ['Bữa sáng', 'Bữa trưa'],
        diets: ['Ăn mặn (Bình thường)', 'Giàu đạm (High-Protein)'],
        regions: ['Miền Trung', 'Món nước (Phở, Bún, Mì)'],
        dishtypes: ['Canh / Súp'],
    },
    {
        name: 'Cao lầu Hội An',
        description: 'Sợi mì cao lầu dai thơm, thịt xá xíu đậm vị, rau đắng tươi mát và bánh đa chiên giòn đặc trưng phố cổ.',
        source: 'User',
        image: 'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/18/Cao_l%E1%BA%A7u_%28144854_994%29.jpg/960px-Cao_l%E1%BA%A7u_%28144854_994%29.jpg',
        video: 'https://www.youtube.com/watch?v=Fmebc_dqPnM',
        servings: 2,
        cookTimeMinutes: 40,
        difficulty: 'Trung bình',
        status: 'Đã duyệt',
        chef_tips: 'Nước sốt xá xíu chỉ rưới khoảng 2-3 muỗng canh mỗi tô để sợi mì thấm đều mà vẫn giữ độ dai.',
        ingredients: [
            { name: 'Thịt ba chỉ heo', quantity: 250, unit: 'g' },
            { name: 'Bánh phở tươi', quantity: 300, unit: 'g' },
            { name: 'Giá đỗ', quantity: 100, unit: 'g' },
            { name: 'Rau sống tổng hợp', quantity: 120, unit: 'g' },
        ],
        steps: [
            { description: 'Ướp thịt với ngũ vị hương, tỏi băm, nước tương và chút mật ong trong 20 phút.' },
            { description: 'Rim chín mềm thịt để lấy nước sốt xá xíu đậm màu rồi thái lát mỏng.' },
            { description: 'Trộn mì với giá trụng, rau sống, thịt xá xíu, chan ít nước sốt và bánh đa giòn.' },
        ],
        nutritionAnalysis: { calories: 520, protein: 24, carbs: 58, fat: 21, sodium: 790, sugars: 7 },
        mealTime: ['Bữa trưa', 'Bữa tối'],
        diets: ['Ăn mặn (Bình thường)'],
        regions: ['Miền Trung', 'Món nước (Phở, Bún, Mì)'],
        dishtypes: ['Trộn / Salad'],
    },
    {
        name: 'Cơm tấm sườn nướng Sài Gòn',
        description: 'Hạt cơm tấm tơi mềm cùng miếng sườn cốt lết nướng mật ong thơm lừng, mỡ hành xanh và đồ chua giòn.',
        source: 'User',
        image: 'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/b0/C%C6%A1m_T%E1%BA%A5m%2C_Da_Nang%2C_Vietnam.jpg/960px-C%C6%A1m_T%E1%BA%A5m%2C_Da_Nang%2C_Vietnam.jpg',
        video: 'https://www.youtube.com/watch?v=h__kLq8NG2I',
        servings: 2,
        cookTimeMinutes: 40,
        difficulty: 'Trung bình',
        status: 'Đã duyệt',
        chef_tips: 'Đập nhẹ miếng sườn và ướp thêm một thìa sữa đặc hoặc mật ong để thịt nướng mềm không bị khô.',
        ingredients: [
            { name: 'Sườn cốt lết heo', quantity: 320, unit: 'g' },
            { name: 'Gạo tấm', quantity: 200, unit: 'g' },
            { name: 'Cà chua', quantity: 100, unit: 'g' },
            { name: 'Nước mắm', quantity: 35, unit: 'ml' },
        ],
        steps: [
            { description: 'Vo sạch gạo tấm và nấu chín với lượng nước vừa phải để hạt cơm tơi ráo.' },
            { description: 'Ướp sườn cốt lết với sả tỏi băm, nước mắm, mật ong và tiêu trong 25 phút rồi nướng vàng.' },
            { description: 'Xếp cơm, sườn nướng, rưới mỡ hành, ăn kèm cà chua dưa leo và nước mắm kẹo.' },
        ],
        nutritionAnalysis: { calories: 610, protein: 35, carbs: 66, fat: 22, sodium: 840, sugars: 8 },
        mealTime: ['Bữa sáng', 'Bữa trưa', 'Bữa tối'],
        diets: ['Ăn mặn (Bình thường)', 'Giàu đạm (High-Protein)'],
        regions: ['Miền Nam'],
        dishtypes: ['Nướng / Áp chảo'],
    },
    {
        name: 'Hủ tiếu Nam Vang',
        description: 'Nước dùng xương ngọt thanh, tôm thịt đầy đặn cùng sợi hủ tiếu dai nhẹ chuẩn vị Sài Gòn.',
        source: 'User',
        image: 'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/f4/H%E1%BB%A7_t%C3%ADu_Nam_Vang_%28h%E1%BB%A7_t%C3%ADu_t%C3%B4m%29%2C_qu%C3%A1n_C%E1%BA%A7u_Tr%E1%BA%AFng%2C_K%C3%AAnh_n%C6%B0%E1%BB%9Bc_%C4%91en_%281%29.jpg/960px-H%E1%BB%A7_t%C3%ADu_Nam_Vang_%28h%E1%BB%A7_t%C3%ADu_t%C3%B4m%29%2C_qu%C3%A1n_C%E1%BA%A7u_Tr%E1%BA%AFng%2C_K%C3%AAnh_n%C6%B0%E1%BB%9Bc_%C4%91en_%281%29.jpg',
        video: 'https://www.youtube.com/watch?v=HdrZcM3DShs',
        servings: 2,
        cookTimeMinutes: 45,
        difficulty: 'Trung bình',
        status: 'Đã duyệt',
        chef_tips: 'Thêm ít tôm khô và củ cải trắng vào nồi hầm xương để nước dùng ngọt tự nhiên.',
        ingredients: [
            { name: 'Tôm tươi', quantity: 180, unit: 'g' },
            { name: 'Bánh phở tươi', quantity: 300, unit: 'g' },
            { name: 'Giá đỗ', quantity: 100, unit: 'g' },
            { name: 'Rau sống tổng hợp', quantity: 100, unit: 'g' },
        ],
        steps: [
            { description: 'Hầm xương heo cùng củ cải trắng và hành tím khoảng 35-40 phút, vớt bọt kỹ.' },
            { description: 'Luộc chín tôm tươi, thịt băm xào tỏi phi thơm để làm topping.' },
            { description: 'Trụng sợi hủ tiếu, giá hẹ, xếp tôm thịt lên trên và chan nước dùng nóng.' },
        ],
        nutritionAnalysis: { calories: 415, protein: 27, carbs: 56, fat: 8, sodium: 780, sugars: 3 },
        mealTime: ['Bữa sáng', 'Bữa tối'],
        diets: ['Ăn mặn (Bình thường)', 'Eat Clean'],
        regions: ['Miền Nam', 'Món nước (Phở, Bún, Mì)'],
        dishtypes: ['Canh / Súp'],
    },
    {
        name: 'Gỏi cuốn tôm thịt tươi mát',
        description: 'Món cuốn Eat Clean ít dầu mỡ, đầy đủ đạm và rau xanh, chấm nước mắm chua ngọt hoặc tương đậu.',
        source: 'User',
        image: 'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/03/Summer_roll.jpg/960px-Summer_roll.jpg',
        video: 'https://www.youtube.com/watch?v=eVKj1xQC3rI',
        servings: 2,
        cookTimeMinutes: 20,
        difficulty: 'Dễ',
        status: 'Đã duyệt',
        chef_tips: 'Chỉ nhúng nhanh bánh tráng qua nước lọc rồi đặt lên đĩa ẩm để cuốn không bị rách.',
        ingredients: [
            { name: 'Tôm tươi', quantity: 180, unit: 'g' },
            { name: 'Thịt ba chỉ heo', quantity: 120, unit: 'g' },
            { name: 'Bánh tráng', quantity: 80, unit: 'g' },
            { name: 'Bún tươi', quantity: 120, unit: 'g' },
            { name: 'Rau sống tổng hợp', quantity: 150, unit: 'g' },
        ],
        steps: [
            { description: 'Luộc chín tôm và thịt ba chỉ, bóc vỏ tôm chẻ đôi, thái lát mỏng thịt.' },
            { description: 'Làm ẩm bánh tráng, xếp rau sống, bún, thịt và tôm rồi cuộn chặt tay.' },
            { description: 'Bày ra đĩa, thưởng thức kèm nước mắm chua ngọt hoặc sốt tương đậu phộng.' },
        ],
        nutritionAnalysis: { calories: 320, protein: 26, carbs: 38, fat: 7, sodium: 420, sugars: 4 },
        mealTime: ['Bữa trưa', 'Ăn vặt', 'Bữa tối'],
        diets: ['Eat Clean', 'Low-Carb'],
        regions: ['Miền Nam'],
        dishtypes: ['Trộn / Salad'],
    },
    {
        name: 'Bánh mì thịt nướng Việt Nam',
        description: 'Ổ bánh mì vỏ giòn rụm kẹp thịt nướng sả thơm lừng, đồ chua giòn ngọt và ngò rí tươi mát.',
        source: 'User',
        image: 'https://upload.wikimedia.org/wikipedia/commons/0/0c/B%C3%A1nh_m%C3%AC_th%E1%BB%8Bt_n%C6%B0%E1%BB%9Bng.png',
        video: 'https://www.youtube.com/watch?v=5dX-hXxKM8E',
        servings: 2,
        cookTimeMinutes: 25,
        difficulty: 'Dễ',
        status: 'Đã duyệt',
        chef_tips: 'Nướng sơ ổ bánh mì trong lò 2 phút trước khi kẹp nhân để lớp vỏ giòn tan.',
        ingredients: [
            { name: 'Thịt ba chỉ heo', quantity: 220, unit: 'g' },
            { name: 'Rau sống tổng hợp', quantity: 80, unit: 'g' },
            { name: 'Sả & hành tỏi', quantity: 30, unit: 'g' },
            { name: 'Nước mắm', quantity: 20, unit: 'ml' },
        ],
        steps: [
            { description: 'Ướp thịt với sả tỏi băm, nước mắm, tiêu và chút mật ong 15 phút.' },
            { description: 'Nướng vàng thịt trên chảo gang hoặc nồi chiên không dầu khoảng 10 phút.' },
            { description: 'Xẻ dọc bánh mì nóng giòn, kẹp thịt nướng, dưa leo, ngò rí và đồ chua.' },
        ],
        nutritionAnalysis: { calories: 465, protein: 22, carbs: 50, fat: 19, sodium: 690, sugars: 6 },
        mealTime: ['Bữa sáng', 'Ăn vặt'],
        diets: ['Ăn mặn (Bình thường)'],
        regions: ['Miền Nam'],
        dishtypes: ['Nướng / Áp chảo'],
    },
    {
        name: 'Bánh xèo miền Tây giòn rụm',
        description: 'Vỏ bánh nghệ vàng giòn tan nhân tôm thịt giá đỗ, cuộn cùng rau rừng xanh mướt chấm nước mắm chua ngọt.',
        source: 'User',
        image: 'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a5/B%C3%A1nh_x%C3%A8o_with_n%C6%B0%E1%BB%9Bc_m%E1%BA%AFm.jpg/960px-B%C3%A1nh_x%C3%A8o_with_n%C6%B0%E1%BB%9Bc_m%E1%BA%AFm.jpg',
        video: 'https://www.youtube.com/watch?v=_ArraF_78gg',
        servings: 2,
        cookTimeMinutes: 30,
        difficulty: 'Trung bình',
        status: 'Đã duyệt',
        chef_tips: 'Pha thêm chút nước cốt dừa và giữ lửa vừa đều tay giúp vành bánh mỏng giòn lâu.',
        ingredients: [
            { name: 'Bột gạo', quantity: 200, unit: 'g' },
            { name: 'Tôm tươi', quantity: 150, unit: 'g' },
            { name: 'Giá đỗ', quantity: 150, unit: 'g' },
            { name: 'Rau sống tổng hợp', quantity: 180, unit: 'g' },
        ],
        steps: [
            { description: 'Khuấy đều bột gạo, bột nghệ, nước lọc, hành lá cắt nhỏ và ít muối.' },
            { description: 'Xào sơ tôm thịt, láng mỏng bột trên chảo nóng, thêm giá đỗ rồi đậy vung 2 phút.' },
            { description: 'Mở vung rưới chút dầu viền cho vỏ giòn vàng rồi gập đôi bánh, dọn kèm rau sống và nước mắm.' },
        ],
        nutritionAnalysis: { calories: 440, protein: 20, carbs: 55, fat: 15, sodium: 610, sugars: 5 },
        mealTime: ['Bữa trưa', 'Bữa tối'],
        diets: ['Ăn mặn (Bình thường)'],
        regions: ['Miền Tây', 'Miền Nam'],
        dishtypes: ['Xào / Rim'],
    },
    {
        name: 'Canh chua cá lóc miền Tây',
        description: 'Món canh dân dã thanh mát chuẩn vị sông nước với cá lóc ngọt thịt, cà chua, thơm và giá đỗ.',
        source: 'User',
        image: 'https://upload.wikimedia.org/wikipedia/commons/a/a0/Canhchua2.jpg',
        video: 'https://www.youtube.com/watch?v=AQoI-o35EMA',
        servings: 3,
        cookTimeMinutes: 25,
        difficulty: 'Dễ',
        status: 'Đã duyệt',
        chef_tips: 'Thả cá vào khi nước đã sôi bùng và không đảo mạnh để thịt cá trắng chắc không bị tanh.',
        ingredients: [
            { name: 'Cá lóc', quantity: 400, unit: 'g' },
            { name: 'Cà chua', quantity: 150, unit: 'g' },
            { name: 'Thơm (dứa)', quantity: 120, unit: 'g' },
            { name: 'Giá đỗ', quantity: 100, unit: 'g' },
            { name: 'Nước mắm', quantity: 25, unit: 'ml' },
        ],
        steps: [
            { description: 'Làm sạch cá lóc, cắt khứa vừa ăn; xào sơ cà chua và thơm để tạo màu đẹp.' },
            { description: 'Đổ nước đun sôi với nước cốt me, thả cá lóc vào nấu chín trong 8-10 phút.' },
            { description: 'Thêm giá đỗ, nêm nước mắm vừa ăn, tắt bếp rắc ngò om và ớt lát.' },
        ],
        nutritionAnalysis: { calories: 225, protein: 26, carbs: 14, fat: 6, sodium: 590, sugars: 7 },
        mealTime: ['Bữa trưa', 'Bữa tối'],
        diets: ['Eat Clean', 'Low-Carb', 'Giàu đạm (High-Protein)'],
        regions: ['Miền Tây', 'Cơm nhà dân dã'],
        dishtypes: ['Canh / Súp'],
    },
    {
        name: 'Thịt kho trứng nước dừa',
        description: 'Món cơm nhà truyền thống mềm tan đậm đà hương nước mắm và vị béo ngọt dịu của nước dừa tươi.',
        source: 'User',
        image: 'https://upload.wikimedia.org/wikipedia/commons/5/5b/Caramelized_Pork_and_Eggs.jpg',
        video: 'https://www.youtube.com/watch?v=k2ZmbUuXNRw',
        servings: 4,
        cookTimeMinutes: 55,
        difficulty: 'Dễ',
        status: 'Đã duyệt',
        chef_tips: 'Kho lửa liu riu không đậy vung và dùng nước dừa tươi giúp thịt lên màu cánh gián tự nhiên rất đẹp.',
        ingredients: [
            { name: 'Thịt ba chỉ heo', quantity: 500, unit: 'g' },
            { name: 'Trứng gà', quantity: 240, unit: 'g' },
            { name: 'Nước mắm', quantity: 50, unit: 'ml' },
            { name: 'Sả & hành tỏi', quantity: 30, unit: 'g' },
        ],
        steps: [
            { description: 'Ướp thịt ba chỉ thái khối vuông với hành tỏi băm, nước mắm, tiêu và chút đường 30 phút.' },
            { description: 'Thắng nước màu vàng cánh gián, đảo săn thịt rồi đổ nước dừa tươi ngập mặt.' },
            { description: 'Kho lửa nhỏ 35 phút, cho trứng luộc đã bóc vỏ vào kho thêm 15 phút đến khi mềm thấm.' },
        ],
        nutritionAnalysis: { calories: 485, protein: 24, carbs: 12, fat: 38, sodium: 860, sugars: 8 },
        mealTime: ['Bữa trưa', 'Bữa tối'],
        diets: ['Low-Carb', 'Keto', 'Ăn mặn (Bình thường)'],
        regions: ['Cơm nhà dân dã', 'Miền Nam'],
        dishtypes: ['Xào / Rim'],
    },
    {
        name: 'Cơm lam Tây Nguyên & xôi gấc dẻo thơm',
        description: 'Gạo nếp thơm nấu trong ống tre chín dẻo, gợi nhớ hương vị núi rừng Tây Nguyên mộc mạc.',
        source: 'User',
        image: 'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/d9/Paung_din.JPG/960px-Paung_din.JPG',
        video: 'https://www.youtube.com/watch?v=b93yzXhfSK8',
        servings: 2,
        cookTimeMinutes: 45,
        difficulty: 'Trung bình',
        status: 'Đã duyệt',
        chef_tips: 'Ngâm gạo nếp 4-6 tiếng trước khi nấu giúp hạt cơm chín dẻo đều cả trong lẫn ngoài.',
        ingredients: [
            { name: 'Gạo nếp', quantity: 280, unit: 'g' },
            { name: 'Sả & hành tỏi', quantity: 10, unit: 'g' },
        ],
        steps: [
            { description: 'Ngâm gạo nếp với nước sạch và chút muối khoảng 4 tiếng rồi để ráo.' },
            { description: 'Cho gạo vào ống tre (hoặc chén chịu nhiệt bọc lá chuối) cùng nước dừa vừa xâm xấp.' },
            { description: 'Nướng hoặc hấp chín đều khoảng 35-40 phút, dùng nóng với muối vừng đậu phộng.' },
        ],
        nutritionAnalysis: { calories: 360, protein: 8, carbs: 76, fat: 2, sodium: 180, sugars: 2 },
        mealTime: ['Bữa sáng', 'Ăn vặt'],
        diets: ['Ăn chay (Vegetarian)', 'Ăn thuần chay (Vegan)', 'Eat Clean'],
        regions: ['Tây Nguyên'],
        dishtypes: ['Nướng / Áp chảo'],
    },
];

async function findPlaceholderPhone(base = 200) {
    for (let i = base; i < base + 100; i++) {
        const candidate = `090000${String(i).padStart(4, '0')}`;
        const exists = await User.exists({ phone: candidate });
        if (!exists) return candidate;
    }
    return `09${String(Math.floor(10000000 + Math.random() * 89999999))}`;
}

async function runSeed() {
    const uri =
        process.env.MONGODB_URI ||
        `mongodb+srv://${process.env.DB_USER}:${process.env.DB_PASS}@${process.env.DB_SERVER}/${process.env.DB_DATABASE}`;

    await mongoose.connect(uri);

    // 1. Roles
    for (const role of DEFAULT_ROLES) {
        await Role.findByIdAndUpdate(role._id, role, { upsert: true, new: true });
    }

    // 2. Tags chuẩn Việt Nam
    const tagMap = {};
    for (const tag of DEFAULT_TAGS) {
        const doc = await Tag.findOneAndUpdate(
            { name: tag.name, type: tag.type },
            { $set: { order: tag.order }, $setOnInsert: { name: tag.name, type: tag.type } },
            { upsert: true, new: true }
        );
        tagMap[tag.name] = doc._id;
    }

    // 3. Tác giả công thức mẫu (không tạo Admin mật khẩu yếu!)
    let author = await User.findOne({ email: 'chef.vi@cookingrecipes.vn' });
    if (!author) {
        author = await User.findOne({ role: 1 });
    }
    if (!author) {
        const randomPwd = crypto.randomBytes(16).toString('base64url');
        author = await User.create({
            username: 'Bếp Trưởng Việt',
            email: 'chef.vi@cookingrecipes.vn',
            phone: await findPlaceholderPhone(200),
            password: await BcryptUtil.hash(randomPwd),
            role: 3,
            isVerified: true,
            isSurveyDone: true,
        });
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

    // 5. Recipes (idempotent upsert + cập nhật ảnh thật nếu bản cũ dùng placeholder)
    let addedRecipes = 0;
    let updatedRecipes = 0;
    for (const r of VI_RECIPES) {
        const exists = await Recipe.findOne({ name: r.name });
        if (exists) {
            let needsSave = false;
            if (!exists.image || exists.image.includes('placehold.co/')) {
                exists.image = r.image;
                needsSave = true;
            }
            if (!exists.video && r.video) {
                exists.video = r.video;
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
            author: author._id,
            source: r.source,
            image: r.image,
            video: r.video || '',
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
