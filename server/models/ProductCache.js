const mongoose = require('mongoose');

const ProductCacheSchema = new mongoose.Schema({
  barcode: { type: String, required: true, unique: true, trim: true }, // Mã vạch làm khóa chính
  name: { type: String, required: true, trim: true },
  category: { type: String, default: 'Khác' },
  image_url: { type: String, default: '' },
  unit: { type: String, default: 'cái' },
  storage: { type: String, default: 'Tủ bếp' },
  description: { type: String, default: '' },
  nutrients: {
    calories: { type: Number, default: 0 },
    fat: { type: Number, default: 0 },
    carbs: { type: Number, default: 0 },
    protein: { type: Number, default: 0 }
  },
  source: { type: String, default: 'Admin' } // OpenFoodFacts | Gemini AI | Admin
}, { timestamps: true });

module.exports = mongoose.model('ProductCache', ProductCacheSchema);
