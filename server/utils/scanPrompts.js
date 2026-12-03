// utils/scanPrompts.js
const { Type: SchemaType } = require("../config/gemini");

const getTodayDate = () => new Date().toISOString().split('T')[0];

// =================================================================
// 1. GEMINI STRUCTURED OUTPUT SCHEMAS
// =================================================================

const barcodeSchema = {
  type: SchemaType.OBJECT,
  properties: {
    found: { type: SchemaType.BOOLEAN },
    is_food: { type: SchemaType.BOOLEAN },
    name: { type: SchemaType.STRING },
    category: { 
      type: SchemaType.STRING,
      description: "Chọn 1 trong: Thịt, Hải sản, Rau củ, Trái cây, Trứng/Sữa, Gia vị/Đồ khô, Đồ uống, Khác"
    },
    image_url: { type: SchemaType.STRING },
    unit: { type: SchemaType.STRING, description: "hộp, gói, chai, lon, cái, kg" },
    storage: { 
      type: SchemaType.STRING,
      description: "Ngăn mát, Ngăn đông, hoặc Tủ bếp"
    },
    nutrients: {
      type: SchemaType.OBJECT,
      properties: {
        calories: { type: SchemaType.NUMBER, description: "kcal" },
        fat: { type: SchemaType.NUMBER, description: "g" },
        carbs: { type: SchemaType.NUMBER, description: "g" },
        protein: { type: SchemaType.NUMBER, description: "g" }
      },
      required: ["calories", "fat", "carbs", "protein"]
    },
    description: { type: SchemaType.STRING }
  },
  required: ["found", "is_food", "name", "category", "unit", "storage", "nutrients"]
};

const imageScanSchema = {
  type: SchemaType.ARRAY,
  description: "Danh sách nguyên liệu thực phẩm nhận diện được trong ảnh",
  items: {
    type: SchemaType.OBJECT,
    properties: {
      name: { 
        type: SchemaType.STRING,
        description: "Tên nguyên liệu tiếng Việt chuẩn, viết hoa chữ cái đầu (VD: Cà chua, Thịt ba chỉ)"
      },
      category: { 
        type: SchemaType.STRING,
        description: "Thịt, Hải sản, Rau củ, Trái cây, Trứng/Sữa, Gia vị, hoặc Khác"
      },
      quantity: { 
        type: SchemaType.NUMBER,
        description: "Số lượng ước lượng (VD: 2)"
      },
      unit: { 
        type: SchemaType.STRING,
        description: "Đơn vị tự nhiên: củ, quả, trái, con, bó, kg, g, cái, hộp"
      },
      weight: { 
        type: SchemaType.NUMBER,
        description: "Khối lượng ước tính tính theo gram (g)"
      },
      calories: { 
        type: SchemaType.NUMBER,
        description: "Năng lượng ước tính tính theo kcal"
      },
      expiryDate: { 
        type: SchemaType.STRING,
        description: "Hạn sử dụng định dạng YYYY-MM-DD"
      },
      storage: { 
        type: SchemaType.STRING,
        description: "Ngăn mát, Ngăn đông, hoặc Tủ bếp"
      },
      image_url: { type: SchemaType.STRING },
      note: { 
        type: SchemaType.STRING,
        description: "Mẹo bảo quản nhanh"
      }
    },
    required: ["name", "category", "quantity", "unit", "weight", "calories", "expiryDate", "storage"]
  }
};

const recipeSuggestionSchema = {
  type: SchemaType.ARRAY,
  description: "Danh sách các món ăn gợi ý",
  items: {
    type: SchemaType.OBJECT,
    properties: {
      name: { type: SchemaType.STRING, description: "Tên món ăn tiếng Việt đậm chất gia đình" },
      description: { type: SchemaType.STRING, description: "Mô tả hương vị món ăn ngắn gọn (20-30 từ)" },
      cooking_time: { type: SchemaType.STRING, description: "Thời gian nấu ước tính (VD: 15 phút, 30 phút)" },
      difficulty: { type: SchemaType.STRING, description: "Dễ, Trung bình, hoặc Khó" },
      calories: { type: SchemaType.NUMBER, description: "Tổng calo ước tính cho 1 khẩu phần (kcal)" },
      macros: {
        type: SchemaType.OBJECT,
        properties: {
          protein: { type: SchemaType.NUMBER, description: "Grams protein" },
          carbs: { type: SchemaType.NUMBER, description: "Grams carbs" },
          fat: { type: SchemaType.NUMBER, description: "Grams fat" }
        },
        required: ["protein", "carbs", "fat"]
      },
      all_ingredients: { 
        type: SchemaType.ARRAY, 
        items: { type: SchemaType.STRING },
        description: "Tất cả nguyên liệu cần thiết bao gồm cả gia vị"
      },
      ingredients_used: { 
        type: SchemaType.ARRAY, 
        items: { type: SchemaType.STRING },
        description: "Nguyên liệu đã dùng từ danh sách người dùng đang có"
      },
      ingredients_missing: { 
        type: SchemaType.ARRAY, 
        items: { type: SchemaType.STRING },
        description: "Gia vị hoặc nguyên liệu phụ còn thiếu cần mua thêm"
      },
      steps: { 
        type: SchemaType.ARRAY, 
        items: { type: SchemaType.STRING },
        description: "Các bước nấu chi tiết theo thứ tự"
      },
      chef_tips: { 
        type: SchemaType.STRING,
        description: "Mẹo nhỏ của đầu bếp giúp món ăn thơm ngon và dậy mùi hơn"
      }
    },
    required: ["name", "description", "cooking_time", "difficulty", "calories", "macros", "all_ingredients", "ingredients_used", "steps"]
  }
};

// =================================================================
// 2. PROMPT BUILDERS (WITH INPUT DELIMITERS & NO ROLE CONFLICTS)
// =================================================================

const { getDefaultLang, getCuisineFocus } = require("./i18n");

const getBarcodePrompt = (barcode, productName = null, lang = getDefaultLang()) => {
  if (lang === 'en') {
    return `
ROLE: Nutrition and smart pantry inventory specialist.
TASK: Analyze the scanned barcode product for smart kitchen inventory tracking.

<barcode>${barcode}</barcode>
<product_name>${productName || "Unknown product"}</product_name>

RULES:
1. Respond in English for product name and description.
2. Estimate category, storage unit, optimal storage location ("Ngăn mát" for Fridge, "Ngăn đông" for Freezer, or "Tủ bếp" for Pantry), and baseline nutrition facts.
3. If unrecognizable or non-food, set found: false and is_food: false.
`;
  }

  return `
VAI TRÒ: Chuyên gia dinh dưỡng và quản lý thực phẩm gia đình.
NHIỆM VỤ: Phân tích thông tin sản phẩm từ mã vạch để lưu trữ thông minh vào kho thực phẩm.

<barcode>${barcode}</barcode>
<product_name>${productName || "Chưa rõ tên"}</product_name>

QUY TẮC:
1. Nếu tên sản phẩm rõ ràng, hãy ước tính danh mục, đơn vị lưu kho, vị trí bảo quản (Ngăn mát/Ngăn đông/Tủ bếp) và bảng giá trị dinh dưỡng cơ bản.
2. Nếu không xác định được hoặc sản phẩm không phải thực phẩm ăn uống, đặt found: false, is_food: false.
`;
};

const getImageScanPrompt = (detectedHints = [], lang = getDefaultLang()) => {
  const today = getTodayDate();
  const hintsText = detectedHints.length > 0 
    ? detectedHints.join(", ")
    : (lang === 'en' ? "No auxiliary hints" : "Không có gợi ý phụ trợ");

  if (lang === 'en') {
    return `
ROLE: Food recognition and smart kitchen inventory expert.
TASK: Inspect the image and extract all visible food ingredients in English.

<reference_hints>
${hintsText}
</reference_hints>

RULES:
1. VISUAL PRIORITY: Trust what is visibly present in the photo; use reference hints only as secondary context.
2. NATURAL UNITS: Use practical units (piece, bunch, clove, egg, g, kg, bottle, pack).
3. ESTIMATED EXPIRY (starting from today ${today}):
   - Fresh meat/seafood: +2 days
   - Leafy greens: +4 days
   - Root vegetables/thick-skin fruits: +10 days
   - Dry/canned goods: +180 days
4. STORAGE VALUE: Return "Ngăn đông" (freezer), "Ngăn mát" (fridge), or "Tủ bếp" (pantry) in the storage field.
`;
  }

  return `
VAI TRÒ: Chuyên gia thẩm định thực phẩm và đi chợ truyền thống Việt Nam.
NHIỆM VỤ: Quan sát ảnh thực tế và trích xuất danh sách tất cả các nguyên liệu thực phẩm có trong ảnh.

<reference_hints>
${hintsText}
</reference_hints>

CHIẾN THUẬT NHẬN DIỆN (CHAIN OF THOUGHT):
1. QUAN SÁT THỰC TẾ: Ưu tiên nhận diện trực quan từ ảnh. Chỉ dùng gợi ý phụ trợ làm tham chiếu, không bị chi phối nếu gợi ý sai lệch so với ảnh thật.
2. ĐƠN VỊ TỰ NHIÊN:
   - Củ (Hành, Tỏi, Khoai, Gừng...): Dùng đơn vị "củ".
   - Quả/Trái (Cà chua, Dưa leo, Chanh, Bí, Ớt...): Dùng đơn vị "trái" hoặc "quả".
   - Động vật nguyên con (Cá, Tôm, Mực, Cua...): Dùng đơn vị "con".
   - Rau lá xanh (Rau muống, Cải, Mồng tơi...): Dùng đơn vị "bó".
   - Thịt tươi cắt miếng: Dùng đơn vị "g" hoặc "kg".
3. HẠN BẢO QUẢN ƯỚC TÍNH (Tính từ ngày hôm nay ${today}):
   - Thịt, cá, hải sản tươi: +2 ngày.
   - Rau lá: +4 ngày.
   - Củ/Quả vỏ dày: +10 ngày.
   - Đồ khô, đồ hộp: +180 ngày.
4. NƠI BẢO QUẢN TỐI ƯU:
   - Thịt/cá sống: "Ngăn đông" hoặc "Ngăn mát"
   - Rau tươi, trứng, sữa: "Ngăn mát"
   - Gia vị, đồ khô, hành tỏi: "Tủ bếp"
`;
};

const getRecipeSuggestionPrompt = (ingredients, userContext = "", excludedRecipes = [], count = 4, lang = getDefaultLang()) => {
  const listStr = Array.isArray(ingredients) ? ingredients.join(", ") : (ingredients || (lang === 'en' ? "Available ingredients" : "Thực phẩm có sẵn"));
  const cuisineFocus = getCuisineFocus(lang);
  
  const avoidStr = excludedRecipes.length > 0 
      ? `\n<avoid_recipes>${excludedRecipes.join(", ")}</avoid_recipes>\n` 
      : "";

  if (lang === 'en') {
    return `
ROLE: Practical home-cooking chef and nutrition advisor.
TASK: Suggest exactly ${count} delicious, realistic recipes in English tailored to "${cuisineFocus}", making the best use of available ingredients.

<available_ingredients>
${listStr}
</available_ingredients>

<cuisine_focus>
${cuisineFocus}
</cuisine_focus>

<user_context>
${userContext || "Everyday healthy home meal"}
</user_context>
${avoidStr}

RULES:
1. Prioritize perishable ingredients (meat, fish, fresh greens) before pantry staples.
2. NO Ghost Ingredients: Do NOT invent main proteins or vegetables that are not listed (only basic pantry seasonings like oil, salt, pepper, soy/fish sauce, sugar, garlic are assumed).
3. Provide realistic cooking times (e.g., "15 mins") and non-zero calories & macros per serving.
4. For the difficulty field, use "Dễ", "Trung bình", or "Khó" to match database enum constraints.
`;
  }

  return `
VAI TRÒ: Bếp trưởng am hiểu ẩm thực thực tế và lành mạnh (${cuisineFocus}).
NHIỆM VỤ: Gợi ý đúng ${count} món ăn thơm ngon, dễ nấu, phù hợp định hướng "${cuisineFocus}" và tối ưu hóa nguyên liệu đang có sẵn.

<available_ingredients>
${listStr}
</available_ingredients>

<user_context>
${userContext || "Bữa cơm gia đình hàng ngày"}
</user_context>
${avoidStr}

🧠 CHIẾN THUẬT NẤU NƯỚNG & NGUYÊN TẮC BẮT BUỘC:
1. ƯU TIÊN TIÊU THỤ: Ưu tiên dùng các nguyên liệu tươi sống dễ hỏng (thịt, cá, rau lá) trước, đồ khô và gia vị dùng sau.
2. PHỐI HỢP HỢP VỊ: Ghép đạm + rau/củ sẵn có theo văn hóa ẩm thực Việt (VD: Canh sườn nấu bí, Thịt kho trứng, Trứng chiên cà chua).
3. CÂN BỐ THỰC ĐƠN: Chia đều các món thành món chính đậm vị, món canh thanh nhiệt hoặc món xào nhanh.
4. KHÔNG BỊA NGUYÊN LIỆU CHÍNH (NO Ghost Ingredients):
   - Không thấy thịt bò thì KHÔNG gợi ý món bò.
   - Không thấy cá thì KHÔNG gợi ý món cá.
   - Chỉ được dùng nguyên liệu có sẵn + gia vị cơ bản gia đình (dầu ăn, mắm, muối, đường, tiêu, hành tỏi).
5. DINH DƯỠNG & THỜI GIAN:
   - Ước lượng thời gian nấu thực tế (VD: Trứng chiên 10-15 phút, Thịt kho 35-45 phút).
   - Tính toán chỉ số calo (kcal) và macro (protein, carbs, fat) cụ thể cho 1 khẩu phần ăn, không để số 0.
`;
};

module.exports = { 
  barcodeSchema,
  imageScanSchema,
  recipeSuggestionSchema,
  getBarcodePrompt, 
  getImageScanPrompt, 
  getRecipeSuggestionPrompt
};
