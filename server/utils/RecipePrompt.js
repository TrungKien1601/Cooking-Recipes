const { Type: SchemaType } = require("../config/gemini");
const { getDefaultLang } = require("./i18n");

const nutritionAnalysisSchema = {
  type: SchemaType.OBJECT,
  description: "Bảng phân tích dinh dưỡng cho 1 khẩu phần ăn (1 người)",
  properties: {
    calories: { type: SchemaType.NUMBER, description: "Calo cho 1 người (kcal - làm tròn số nguyên)" },
    protein: { type: SchemaType.NUMBER, description: "Grams đạm" },
    carbs: { type: SchemaType.NUMBER, description: "Grams tinh bột" },
    fat: { type: SchemaType.NUMBER, description: "Grams chất béo" },
    sodium: { type: SchemaType.NUMBER, description: "Milligrams natri" },
    sugars: { type: SchemaType.NUMBER, description: "Grams đường" }
  },
  required: ["calories", "protein", "carbs", "fat", "sodium", "sugars"]
};

const getNutritionAnalysisPrompt = (ingredients, servings = 1, lang = getDefaultLang()) => {
  const ingredientsText = (ingredients || []).map(i => {
    const weight = parseFloat(i.weight) || 0;
    const quantity = parseFloat(i.quantity) || 0;
    let unit = i.unit ? i.unit.trim() : '';

    if (weight > 0) {
       if (!unit) unit = 'g'; 
       return `- ${weight}${unit} ${i.name}`;
    }
    if (quantity > 0) {
       return `- ${quantity} ${unit} ${i.name}`;
    }
    return `- ${i.name}`;
  }).join('\n');

  if (lang === 'en') {
    return `
ROLE: Registered dietitian and nutrition analyst.
TASK: Analyze the ingredients below and calculate nutrition FOR 1 SERVING (1 person) when the dish is prepared for ${servings} serving(s).

<ingredients>
${ingredientsText}
</ingredients>

<servings>
${servings}
</servings>

RULES:
1. Sum the total nutrition of all listed ingredients using standard food composition databases (e.g., USDA).
2. If weight is specified in grams ('g' or 'gram'), compute accurately by weight.
3. If qualitative units are used (piece, clove, tbsp, cup...), estimate standard real-world weights (e.g., 1 medium potato ~ 150g, 1 egg ~ 50g).
4. DIVIDE the total by ${servings} to get nutrition per single serving.
5. Return 0 if a metric cannot be determined.
`;
  }

  return `
VAI TRÒ: Chuyên gia dinh dưỡng và phân tích khẩu phần ăn theo chuẩn khoa học.
NHIỆM VỤ: Phân tích danh sách nguyên liệu và tính toán dinh dưỡng CHO 1 KHẨU PHẦN ĂN (1 người) dựa trên món ăn chuẩn bị cho ${servings} người.

<ingredients>
${ingredientsText}
</ingredients>

<servings>
${servings}
</servings>

QUY TẮC TÍNH TOÁN:
1. Tính TỔNG dinh dưỡng của toàn bộ nguyên liệu trên theo bảng thành phần thực phẩm tiêu chuẩn (như USDA/Viện Dinh dưỡng Quốc gia).
2. Nếu đơn vị là gram ('g' hoặc 'gram'), tính chính xác theo khối lượng.
3. Nếu đơn vị định tính (củ, trái, quả, muỗng, thìa, chén, bát...), ước lượng theo khối lượng trung bình thực tế (VD: 1 củ khoai tây ~ 150g, 1 quả trứng ~ 50g).
4. CHIA TỔNG ĐÓ cho ${servings} để ra dinh dưỡng cho 1 người ăn.
5. Nếu không xác định được số liệu nào, trả về 0.
`;
};

module.exports = { 
  nutritionAnalysisSchema,
  getNutritionAnalysisPrompt 
};
