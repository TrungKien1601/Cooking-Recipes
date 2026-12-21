/**
 * Script nạp dữ liệu Demo Tiếng Anh (International White-Label Demo Seed)
 * Chạy an toàn nhiều lần (idempotent) trên MongoDB demo:
 *   npm run seed:demo-en
 * Hoặc xóa sạch toàn bộ dữ liệu demo cũ (chỉ dùng trên DB demo/staging):
 *   node seeds/seedDemoEn.js --reset
 */
require('dotenv').config();
const mongoose = require('mongoose');
const connectDB = require('../config/db');
const Role = require('../models/Role');
const User = require('../models/User');
const Tag = require('../models/Tag');
const MasterIngredient = require('../models/MasterIngredients');
const Recipe = require('../models/Recipe');
const BcryptUtil = require('../utils/BcryptUtils');

const DEMO_ROLES = [
    { _id: 1, roleName: 'Administrator' },
    { _id: 2, roleName: 'Moderator' },
    { _id: 3, roleName: 'User' },
];

const DEMO_TAGS = [
    // Giờ ăn (Meal Time)
    { name: 'Breakfast', type: 'Giờ ăn' },
    { name: 'Lunch', type: 'Giờ ăn' },
    { name: 'Dinner', type: 'Giờ ăn' },
    { name: 'Snack', type: 'Giờ ăn' },
    // Chế độ ăn kiêng (Diets)
    { name: 'High-Protein', type: 'Chế độ ăn kiêng' },
    { name: 'Keto', type: 'Chế độ ăn kiêng' },
    { name: 'Vegan', type: 'Chế độ ăn kiêng' },
    { name: 'Low-Carb', type: 'Chế độ ăn kiêng' },
    // Vùng miền / Ẩm thực (Cuisine / Region)
    { name: 'Mediterranean', type: 'Vùng miền' },
    { name: 'American', type: 'Vùng miền' },
    { name: 'Asian Fusion', type: 'Vùng miền' },
    // Cách chế biến (Cooking Method)
    { name: 'Grilled', type: 'Cách chế biến' },
    { name: 'Pan-Seared', type: 'Cách chế biến' },
    { name: 'No-Cook Bowl', type: 'Cách chế biến' },
    // Danh mục thực phẩm (Ingredient Categories)
    { name: 'Poultry & Meat', type: 'Danh mục thực phẩm' },
    { name: 'Seafood', type: 'Danh mục thực phẩm' },
    { name: 'Vegetables & Greens', type: 'Danh mục thực phẩm' },
    { name: 'Grains & Dairy', type: 'Danh mục thực phẩm' },
    // Survey options (Mục tiêu, Dị ứng, Sức khỏe, Thói quen)
    { name: 'Lose Weight', type: 'Mục tiêu dinh dưỡng' },
    { name: 'Build Muscle', type: 'Mục tiêu dinh dưỡng' },
    { name: 'Maintain Wellness', type: 'Mục tiêu dinh dưỡng' },
    { name: 'Peanuts', type: 'Dị ứng' },
    { name: 'Shellfish', type: 'Dị ứng' },
    { name: 'Dairy', type: 'Dị ứng' },
    { name: 'Low Sodium', type: 'Tình trạng sức khoẻ' },
    { name: 'Light Dinner', type: 'Thói quen' },
];

const DEMO_INGREDIENTS = [
    {
        name: 'Chicken Breast',
        synonyms: ['chicken fillet', 'boneless chicken'],
        categoryTag: 'Poultry & Meat',
        nutritionPer100g: { calories: 165, protein: 31, carbs: 0, fat: 3.6, sodium: 74, sugars: 0 },
    },
    {
        name: 'Atlantic Salmon',
        synonyms: ['salmon fillet', 'fresh salmon'],
        categoryTag: 'Seafood',
        nutritionPer100g: { calories: 208, protein: 20, carbs: 0, fat: 13, sodium: 59, sugars: 0 },
    },
    {
        name: 'Avocado',
        synonyms: ['ripe avocado'],
        categoryTag: 'Vegetables & Greens',
        nutritionPer100g: { calories: 160, protein: 2, carbs: 8.5, fat: 14.7, sodium: 7, sugars: 0.7 },
    },
    {
        name: 'Egg',
        synonyms: ['chicken egg', 'whole egg'],
        categoryTag: 'Grains & Dairy',
        nutritionPer100g: { calories: 143, protein: 12.6, carbs: 0.7, fat: 9.5, sodium: 142, sugars: 0.4 },
    },
    {
        name: 'Quinoa',
        synonyms: ['cooked quinoa', 'white quinoa'],
        categoryTag: 'Grains & Dairy',
        nutritionPer100g: { calories: 120, protein: 4.4, carbs: 21.3, fat: 1.9, sodium: 7, sugars: 0.9 },
    },
    {
        name: 'Broccoli',
        synonyms: ['fresh broccoli florets'],
        categoryTag: 'Vegetables & Greens',
        nutritionPer100g: { calories: 34, protein: 2.8, carbs: 6.6, fat: 0.4, sodium: 33, sugars: 1.7 },
    },
    {
        name: 'Rolled Oats',
        synonyms: ['oatmeal', 'oats'],
        categoryTag: 'Grains & Dairy',
        nutritionPer100g: { calories: 389, protein: 16.9, carbs: 66.3, fat: 6.9, sodium: 2, sugars: 1 },
    },
    {
        name: 'Greek Yogurt',
        synonyms: ['plain yogurt'],
        categoryTag: 'Grains & Dairy',
        nutritionPer100g: { calories: 59, protein: 10, carbs: 3.6, fat: 0.4, sodium: 36, sugars: 3.2 },
    },
    {
        name: 'Lean Beef',
        synonyms: ['beef sirloin', 'steak'],
        categoryTag: 'Poultry & Meat',
        nutritionPer100g: { calories: 250, protein: 26, carbs: 0, fat: 15, sodium: 72, sugars: 0 },
    },
    {
        name: 'Cherry Tomato',
        synonyms: ['tomato', 'grape tomato'],
        categoryTag: 'Vegetables & Greens',
        nutritionPer100g: { calories: 18, protein: 0.9, carbs: 3.9, fat: 0.2, sodium: 5, sugars: 2.6 },
    },
];

const DEMO_RECIPES = [
    {
        name: 'Grilled Chicken Avocado Power Bowl',
        description: 'High-protein grilled chicken breast over fluffy quinoa, creamy avocado, and roasted cherry tomatoes.',
        source: 'User',
        image: 'https://placehold.co/800x600/2E7D32/FFFFFF.png?text=Chicken+Avocado+Bowl',
        servings: 1,
        cookTimeMinutes: 20,
        difficulty: 'Dễ',
        status: 'Đã duyệt',
        chef_tips: 'Let the grilled chicken rest 5 minutes before slicing to lock in juices.',
        ingredients: [
            { name: 'Chicken Breast', quantity: 180, unit: 'g' },
            { name: 'Quinoa', quantity: 120, unit: 'g' },
            { name: 'Avocado', quantity: 80, unit: 'g' },
            { name: 'Cherry Tomato', quantity: 60, unit: 'g' },
        ],
        steps: [
            { description: 'Season chicken breast with olive oil, garlic powder, salt, and black pepper.' },
            { description: 'Grill over medium-high heat for 6 minutes per side until internal temperature reaches 74°C.' },
            { description: 'Assemble cooked quinoa, sliced avocado, cherry tomatoes, and chicken in a bowl.' },
        ],
        nutritionAnalysis: { calories: 520, protein: 46, carbs: 32, fat: 22, sodium: 340, sugars: 3 },
        mealTime: ['Lunch', 'Dinner'],
        diets: ['High-Protein'],
        regions: ['American'],
        dishtypes: ['Grilled'],
    },
    {
        name: 'Pan-Seared Salmon & Garlic Broccoli',
        description: 'Crispy-skin Atlantic salmon paired with tender-crisp steamed broccoli and lemon herb glaze.',
        source: 'User',
        image: 'https://placehold.co/800x600/D97706/FFFFFF.png?text=Salmon+%26+Broccoli',
        servings: 1,
        cookTimeMinutes: 18,
        difficulty: 'Trung bình',
        status: 'Đã duyệt',
        chef_tips: 'Pat the salmon skin completely dry with a paper towel before searing.',
        ingredients: [
            { name: 'Atlantic Salmon', quantity: 180, unit: 'g' },
            { name: 'Broccoli', quantity: 150, unit: 'g' },
        ],
        steps: [
            { description: 'Heat a non-stick skillet over medium heat and sear salmon skin-side down for 4 minutes.' },
            { description: 'Flip and cook 3 more minutes with a squeeze of fresh lemon juice.' },
            { description: 'Lightly sauté steamed broccoli with minced garlic and serve alongside.' },
        ],
        nutritionAnalysis: { calories: 430, protein: 40, carbs: 10, fat: 25, sodium: 280, sugars: 2 },
        mealTime: ['Dinner'],
        diets: ['Keto', 'Low-Carb', 'High-Protein'],
        regions: ['Mediterranean'],
        dishtypes: ['Pan-Seared'],
    },
    {
        name: 'Overnight Berry Greek Yogurt Oats',
        description: 'Creamy protein-packed overnight oats layered with Greek yogurt and antioxidant-rich toppings.',
        source: 'User',
        image: 'https://placehold.co/800x600/7C3AED/FFFFFF.png?text=Overnight+Protein+Oats',
        servings: 1,
        cookTimeMinutes: 5,
        difficulty: 'Dễ',
        status: 'Đã duyệt',
        chef_tips: 'Chill overnight for at least 6 hours for the best pudding-like texture.',
        ingredients: [
            { name: 'Rolled Oats', quantity: 50, unit: 'g' },
            { name: 'Greek Yogurt', quantity: 120, unit: 'g' },
        ],
        steps: [
            { description: 'Combine rolled oats, Greek yogurt, and unsweetened almond milk in a glass jar.' },
            { description: 'Stir well, seal, and refrigerate overnight.' },
            { description: 'Top with fresh berries or chia seeds before serving.' },
        ],
        nutritionAnalysis: { calories: 295, protein: 20, carbs: 40, fat: 5, sodium: 85, sugars: 6 },
        mealTime: ['Breakfast', 'Snack'],
        diets: ['High-Protein'],
        regions: ['American'],
        dishtypes: ['No-Cook Bowl'],
    },
    {
        name: 'Beef & Broccoli Asian Fusion Stir-Fry',
        description: 'Tender seared beef strips tossed with crisp broccoli florets in a light savory ginger-soy glaze.',
        source: 'AI',
        image: 'https://placehold.co/800x600/B91C1C/FFFFFF.png?text=Beef+Broccoli+Stir-Fry',
        servings: 2,
        cookTimeMinutes: 25,
        difficulty: 'Trung bình',
        status: 'Đã duyệt',
        chef_tips: 'Slice beef thinly against the grain so every bite stays tender.',
        ingredients: [
            { name: 'Lean Beef', quantity: 250, unit: 'g' },
            { name: 'Broccoli', quantity: 200, unit: 'g' },
        ],
        steps: [
            { description: 'Marinate sliced beef with soy sauce, garlic, and sesame oil for 10 minutes.' },
            { description: 'Sear beef over high heat for 2 minutes, then toss with blanched broccoli and sauce.' },
        ],
        nutritionAnalysis: { calories: 380, protein: 34, carbs: 14, fat: 20, sodium: 520, sugars: 3 },
        mealTime: ['Lunch', 'Dinner'],
        diets: ['High-Protein', 'Low-Carb'],
        regions: ['Asian Fusion'],
        dishtypes: ['Pan-Seared'],
    },
    {
        name: 'Avocado & Poached Egg Breakfast Toast',
        description: 'Quick savory breakfast combining smashed avocado, seasoned cherry tomatoes, and poached eggs.',
        source: 'User',
        image: 'https://placehold.co/800x600/059669/FFFFFF.png?text=Avocado+Egg+Toast',
        servings: 1,
        cookTimeMinutes: 10,
        difficulty: 'Dễ',
        status: 'Chờ duyệt',
        chef_tips: 'Add a splash of vinegar to simmering water to keep poached egg whites compact.',
        ingredients: [
            { name: 'Avocado', quantity: 90, unit: 'g' },
            { name: 'Egg', quantity: 100, unit: 'g' },
            { name: 'Cherry Tomato', quantity: 50, unit: 'g' },
        ],
        steps: [
            { description: 'Mash avocado with lemon juice and a pinch of sea salt.' },
            { description: 'Poach 2 eggs gently for 3 minutes and layer over avocado toast with halved tomatoes.' },
        ],
        nutritionAnalysis: { calories: 360, protein: 16, carbs: 22, fat: 23, sodium: 240, sugars: 2 },
        mealTime: ['Breakfast'],
        diets: ['High-Protein'],
        regions: ['Mediterranean'],
        dishtypes: ['No-Cook Bowl'],
    },
    {
        name: 'Quinoa & Avocado Vegan Mediterranean Salad',
        description: 'Refreshing plant-based bowl loaded with quinoa, avocado, cherry tomatoes, and steamed broccoli.',
        source: 'User',
        image: 'https://placehold.co/800x600/0D9488/FFFFFF.png?text=Vegan+Quinoa+Bowl',
        servings: 1,
        cookTimeMinutes: 15,
        difficulty: 'Dễ',
        status: 'Chờ duyệt',
        chef_tips: 'Drizzle extra virgin olive oil and oregano just before serving.',
        ingredients: [
            { name: 'Quinoa', quantity: 140, unit: 'g' },
            { name: 'Avocado', quantity: 70, unit: 'g' },
            { name: 'Cherry Tomato', quantity: 80, unit: 'g' },
            { name: 'Broccoli', quantity: 90, unit: 'g' },
        ],
        steps: [
            { description: 'Toss cooled cooked quinoa with diced avocado, cherry tomatoes, and broccoli.' },
            { description: 'Finish with lemon vinaigrette and fresh herbs.' },
        ],
        nutritionAnalysis: { calories: 345, protein: 11, carbs: 42, fat: 15, sodium: 120, sugars: 4 },
        mealTime: ['Lunch'],
        diets: ['Vegan'],
        regions: ['Mediterranean'],
        dishtypes: ['No-Cook Bowl'],
    },
    {
        name: 'Spicy Keto Egg & Avocado Lettuce Cups',
        description: 'Crisp keto snack wraps filled with chopped boiled eggs, diced avocado, and chili flakes.',
        source: 'AI',
        image: 'https://placehold.co/800x600/CA8A04/FFFFFF.png?text=Keto+Egg+Cups',
        servings: 1,
        cookTimeMinutes: 12,
        difficulty: 'Dễ',
        status: 'Từ chối',
        rejectionReason: 'Missing step-by-step seasoning quantities in instructions.',
        chef_tips: 'Serve immediately while lettuce leaves remain crisp.',
        ingredients: [
            { name: 'Egg', quantity: 100, unit: 'g' },
            { name: 'Avocado', quantity: 60, unit: 'g' },
        ],
        steps: [
            { description: 'Mix chopped hard-boiled eggs with mashed avocado and serve in crisp greens.' },
        ],
        nutritionAnalysis: { calories: 270, protein: 14, carbs: 6, fat: 21, sodium: 180, sugars: 1 },
        mealTime: ['Snack'],
        diets: ['Keto', 'Low-Carb'],
        regions: ['American'],
        dishtypes: ['No-Cook Bowl'],
    },
    {
        name: 'Herb-Crusted Chicken & Quinoa Skillet',
        description: 'One-pan weeknight dinner featuring seared chicken breast, broccoli florets, and herbed quinoa.',
        source: 'User',
        image: 'https://placehold.co/800x600/2563EB/FFFFFF.png?text=Chicken+Quinoa+Skillet',
        servings: 2,
        cookTimeMinutes: 35,
        difficulty: 'Khó',
        status: 'Đã duyệt',
        chef_tips: 'Deglaze the skillet with low-sodium broth for extra depth of flavor.',
        ingredients: [
            { name: 'Chicken Breast', quantity: 260, unit: 'g' },
            { name: 'Quinoa', quantity: 160, unit: 'g' },
            { name: 'Broccoli', quantity: 150, unit: 'g' },
        ],
        steps: [
            { description: 'Sear herb-crusted chicken breast until golden on both sides.' },
            { description: 'Simmer quinoa and broccoli in the same pan until tender and fluffy.' },
        ],
        nutritionAnalysis: { calories: 475, protein: 44, carbs: 36, fat: 14, sodium: 310, sugars: 2 },
        mealTime: ['Dinner'],
        diets: ['High-Protein'],
        regions: ['Mediterranean'],
        dishtypes: ['Pan-Seared'],
    },
];

async function runSeed() {
    const args = process.argv.slice(2);
    const shouldReset = args.includes('--reset');
    const forceReset = args.includes('--force');

    if (shouldReset && process.env.NODE_ENV === 'production' && !forceReset) {
        console.error('❌ Refusing --reset in production without --force flag.');
        process.exit(1);
    }

    await connectDB();

    if (shouldReset) {
        console.log('🧹 Resetting demo collections (Recipe, MasterIngredient, Tag)...');
        await Promise.all([
            Recipe.deleteMany({}),
            MasterIngredient.deleteMany({}),
            Tag.deleteMany({}),
        ]);
    }

    // 1. Seed Roles
    for (const role of DEMO_ROLES) {
        await Role.findByIdAndUpdate(role._id, role, { upsert: true, new: true });
    }

    // 2. Seed Demo Accounts (Admin, Safe Public Moderator, Mobile Demo User)
    const adminPassword = process.env.DEMO_ADMIN_PASSWORD || 'DemoAdmin@123';
    const userPassword = process.env.DEMO_USER_PASSWORD || 'DemoUser@123';

    const demoUsers = [
        {
            username: 'Demo Administrator',
            email: 'admin.demo@cookingrecipes.ai',
            phone: '0900000001',
            password: await BcryptUtil.hash(adminPassword),
            role: 1,
            isVerified: true,
            isSurveyDone: true,
        },
        {
            username: 'Demo Moderator',
            email: 'mod.demo@cookingrecipes.ai',
            phone: '0900000002',
            password: await BcryptUtil.hash(adminPassword),
            role: 2,
            isVerified: true,
            isSurveyDone: true,
        },
        {
            username: 'Alex Chef',
            email: 'user.demo@cookingrecipes.ai',
            phone: '0900000003',
            password: await BcryptUtil.hash(userPassword),
            role: 3,
            isVerified: true,
            isSurveyDone: true,
        },
    ];

    const userMap = {};
    for (const u of demoUsers) {
        let doc = await User.findOne({ email: u.email });
        if (!doc) {
            doc = await User.create(u);
        }
        userMap[u.email] = doc;
    }

    // 3. Seed Tags
    const tagMap = {};
    for (const tag of DEMO_TAGS) {
        let doc = await Tag.findOne({ name: tag.name, type: tag.type });
        if (!doc) {
            doc = await Tag.create(tag);
        }
        tagMap[tag.name] = doc._id;
    }

    // 4. Seed MasterIngredients
    const ingredientMap = {};
    for (const ing of DEMO_INGREDIENTS) {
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

    // 5. Seed Recipes
    const authorId = userMap['user.demo@cookingrecipes.ai']._id;
    let createdCount = 0;
    for (const r of DEMO_RECIPES) {
        const exists = await Recipe.findOne({ name: r.name });
        if (exists) continue;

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
            rejectionReason: r.rejectionReason || '',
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
        createdCount++;
    }

    console.log('✅ English Demo Seed Completed:');
    console.log(`   - Roles: ${DEMO_ROLES.length}`);
    console.log(`   - Tags: ${Object.keys(tagMap).length}`);
    console.log(`   - MasterIngredients: ${Object.keys(ingredientMap).length}`);
    console.log(`   - Recipes added: ${createdCount} (total templates: ${DEMO_RECIPES.length})`);
    console.log('   - Demo Accounts:');
    console.log(`     * Admin (full):      admin.demo@cookingrecipes.ai / ${adminPassword}`);
    console.log(`     * Moderator (safe):  mod.demo@cookingrecipes.ai / ${adminPassword}`);
    console.log(`     * Mobile User:       user.demo@cookingrecipes.ai / ${userPassword}`);

    await mongoose.disconnect();
}

if (require.main === module) {
    runSeed().catch(async (err) => {
        console.error('❌ Seed Demo EN failed:', err);
        await mongoose.disconnect().catch(() => {});
        process.exit(1);
    });
}

module.exports = {
    DEMO_ROLES,
    DEMO_TAGS,
    DEMO_INGREDIENTS,
    DEMO_RECIPES,
};
