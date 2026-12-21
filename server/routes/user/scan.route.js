const express = require('express');
const router = express.Router();
const scanController = require('../../controllers/user/scan.controller'); 
const { uploadMixed, uploadScanMemory } = require('../../config/multer'); 
const { aiLimiter } = require('../../middlewares/rateLimiter');
const JwtUtil = require('../../utils/JwtUtils');

// Middleware check token
const JWT = JwtUtil.checkToken;
const JWTOptional = JwtUtil.checkTokenOptional;

// 1. Quét mã vạch (Bảo vệ bằng aiLimiter + Optional Auth để trừ quota Free user nếu đã login)
router.post('/scan/barcode', JWTOptional, aiLimiter, scanController.scanBarcode); 

// 2. Quét ảnh nguyên liệu (Bộ nhớ RAM memoryStorage + aiLimiter)
router.post('/scan/image', JWTOptional, aiLimiter, uploadScanMemory.single('image'), scanController.scanImage);

// 3. Gợi ý món ăn nhanh (Guest & Chef - aiLimiter)
router.post('/scan/suggest-guest', JWTOptional, aiLimiter, scanController.suggestByIngredients);
router.post('/pantry/suggest-chef', JWT, aiLimiter, scanController.suggestRecipes); 

// 4. Upload ảnh thông thường (lưu vào đĩa tĩnh public/uploads)
router.post('/scan/upload-food', JWT, uploadMixed.single('image'), scanController.uploadFoodImage);
router.post('/scan/upload-multiple-foods', JWT, uploadMixed.array('images', 10), scanController.uploadMultipleFoods);

// 5. Lịch sử gợi ý món
router.get('/pantry/history', JWT, scanController.getRecipeHistory);
router.delete('/pantry/history', JWT, scanController.clearRecipeHistory);
router.post('/pantry/history/delete', JWT, scanController.deleteHistoryItems);

// 6. Quản lý kho thực phẩm (Pantry CRUD)
router.get('/pantry', JWT, scanController.getPantry);
router.post('/pantry', JWT, scanController.addToPantry);
router.put('/pantry/:id', JWT, scanController.updateItem);
router.delete('/pantry/:id', JWT, scanController.deleteItem);

module.exports = router;
