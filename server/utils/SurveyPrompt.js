const { Type: SchemaType } = require("../config/gemini");

const mealPlanSchema = {
  type: SchemaType.OBJECT,
  description: "Kế hoạch thực đơn và dinh dưỡng 1 ngày cho người dùng",
  properties: {
    nutritionTargets: {
      type: SchemaType.OBJECT,
      properties: {
        calories: { type: SchemaType.NUMBER, description: "kcal" },
        carbs: { type: SchemaType.NUMBER, description: "grams" },
        protein: { type: SchemaType.NUMBER, description: "grams" },
        fat: { type: SchemaType.NUMBER, description: "grams" },
        water: { type: SchemaType.STRING, description: "Ví dụ: 2.0 - 2.5 lít" }
      },
      required: ["calories", "carbs", "protein", "fat"]
    },
    recommendations: {
      type: SchemaType.ARRAY,
      items: { type: SchemaType.STRING },
      description: "Các lời khuyên dinh dưỡng hữu ích và súc tích"
    },
    foodsToAvoid: {
      type: SchemaType.ARRAY,
      items: { type: SchemaType.STRING },
      description: "Thực phẩm cần tránh hoặc gây dị ứng"
    },
    mealSuggestions: {
      type: SchemaType.ARRAY,
      items: {
        type: SchemaType.OBJECT,
        properties: {
          session: { type: SchemaType.STRING, description: "Bữa Sáng, Bữa Trưa, Bữa Phụ (Chiều), Bữa Tối" },
          name: { type: SchemaType.STRING, description: "Tên món ăn tiếng Việt" },
          difficulty: { type: SchemaType.STRING, description: "Dễ, Trung bình, Khó" },
          calories: { type: SchemaType.NUMBER, description: "kcal" },
          time: { type: SchemaType.STRING, description: "Thời gian nấu (VD: 25 phút)" },
          description: { type: SchemaType.STRING, description: "Mô tả ngắn gọn hương vị" },
          ingredients: { 
            type: SchemaType.ARRAY, 
            items: { type: SchemaType.STRING },
            description: "Danh sách nguyên liệu có định lượng (VD: 150g Ức gà, 1 quả trứng)"
          },
          instructions: { 
            type: SchemaType.ARRAY, 
            items: { type: SchemaType.STRING },
            description: "Các bước nấu"
          },
          macros: {
            type: SchemaType.OBJECT,
            properties: {
              carbs: { type: SchemaType.NUMBER },
              fat: { type: SchemaType.NUMBER },
              protein: { type: SchemaType.NUMBER }
            },
            required: ["carbs", "fat", "protein"]
          }
        },
        required: ["session", "name", "difficulty", "calories", "time", "ingredients", "instructions", "macros"]
      }
    }
  },
  required: ["nutritionTargets", "recommendations", "foodsToAvoid", "mealSuggestions"]
};

const { getDefaultLang, getCuisineFocus } = require("./i18n");

const generateMealPlanPrompt = ({ 
    gender, 
    age, 
    bmi, 
    bmiStatus, 
    goal, 
    targetCalories, 
    healthConditions, 
    habits, 
    diets, 
    exclusions,       
    otherRestrictions,
    lang = getDefaultLang()
}) => {
    const isEn = lang === 'en';
    const cuisineFocus = getCuisineFocus(lang);
    const healthStr = Array.isArray(healthConditions) && healthConditions.length > 0 ? healthConditions.join(', ') : (isEn ? 'None' : 'Không có');
    const habitStr = Array.isArray(habits) && habits.length > 0 ? habits.join(', ') : (isEn ? 'Normal' : 'Bình thường');
    const dietStr = Array.isArray(diets) && diets.length > 0 ? diets.join(', ') : (isEn ? 'Balanced / No restriction' : 'Ăn đa dạng');

    let restrictionList = [];
    if (Array.isArray(exclusions) && exclusions.length > 0) {
        restrictionList = [...exclusions];
    }
    if (otherRestrictions && otherRestrictions.trim() !== '') {
        restrictionList.push(otherRestrictions.trim());
    }
    const restrictionStr = restrictionList.length > 0 ? restrictionList.join(', ') : (isEn ? 'None' : 'Không có');

    if (isEn) {
        return `
ROLE: Clinical Nutritionist & Culinary Meal Planner.
TASK: Build a personalized 1-day meal plan (4 sessions: Breakfast, Lunch, Afternoon Snack, Dinner) in English tailored to the user profile below.

<user_profile>
- Gender: ${gender}
- Age: ${age}
- BMI: ${bmi} (${bmiStatus})
- Goal: ${goal}
- Cuisine / Dietary Focus: ${cuisineFocus}
- Target Calories / Day: ${targetCalories} kcal
- Health Conditions: ${healthStr}
- Eating Habits: ${habitStr}
- Dietary Preferences: ${dietStr}
- ALLERGIES & RESTRICTIONS: ${restrictionStr}
</user_profile>

RULES:
1. Respond in clear, natural English for dish names, recommendations, foodsToAvoid, descriptions, ingredients, and instructions.
2. STRICT SAFETY: NEVER include any ingredient from ALLERGIES & RESTRICTIONS.
3. MACRO BALANCE: Balance protein, carbs, and healthy fats for the user's goal (${goal}).
4. CLEAR QUANTITIES: Specify concrete measurements for every ingredient (e.g., "150g salmon fillet", "1 boiled egg").
5. NUMERIC FIELDS ONLY: Do not include unit strings in numeric fields.
`;
    }

    return `
VAI TRÒ: Chuyên gia dinh dưỡng và Bếp trưởng ẩm thực gia đình Việt Nam.
NHIỆM VỤ: Xây dựng thực đơn dinh dưỡng chi tiết 1 ngày (gồm 4 bữa: Sáng, Trưa, Phụ chiều, Tối) chuẩn món Việt dựa trên hồ sơ thể trạng người dùng.

<user_profile>
- Giới tính: ${gender}
- Tuổi: ${age}
- Chỉ số BMI: ${bmi} (${bmiStatus})
- Mục tiêu: ${goal}
- Phong cách ẩm thực mục tiêu: ${cuisineFocus}
- Calo mục tiêu / ngày: ${targetCalories} kcal
- Tình trạng sức khỏe: ${healthStr}
- Thói quen ăn uống: ${habitStr}
- Chế độ ăn kiêng: ${dietStr}
- ⚠️ DỊ ỨNG & THỰC PHẨM KIÊNG KỴ: ${restrictionStr}
</user_profile>

QUY TẮC BẮT BUỘC:
1. ẨM THỰC VIỆT NAM: Các món ăn quen thuộc, nguyên liệu dễ mua tại chợ hoặc siêu thị Việt Nam.
2. AN TOÀN TUYỆT ĐỐI: TUYỆT ĐỐI KHÔNG dùng bất kỳ nguyên liệu nào thuộc danh sách DỊ ỨNG & KIÊNG KỴ. Nếu món truyền thống có nguyên liệu kỵ, hãy thay thế bằng nguyên liệu an toàn.
3. CÂN ĐỐI MACRO: Phân bổ hợp lý đạm (protein), tinh bột (carbs), chất béo tốt (fat) phù hợp với mục tiêu ${goal}.
4. ĐỊNH LƯỢNG RÕ RÀNG: Mỗi nguyên liệu phải có khối lượng hoặc số lượng ước lượng cụ thể (VD: 150g Cá lóc, 1 bìa Đậu phụ, 1 quả Trứng).
5. CHỈ SỐ LÀ SỐ NGUYÊN HOẶC SỐ THẬP PHÂN: Không thêm hậu tố đơn vị vào trường số.
`;
};

module.exports = {
    mealPlanSchema,
    generateMealPlanPrompt
};
