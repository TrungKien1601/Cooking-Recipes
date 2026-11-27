const express = require('express');
const router = express.Router();
const RecipeController = require('../../controllers/admin/recipe.controller');

const JwtUtil = require('../../utils/JwtUtils');
const { requireStaff, requireAdminOnly } = require('../../middlewares/adminAuth');
const { uploadMixed } = require('../../config/multer');

// Lấy danh sách (Staff)
router.get('/', JwtUtil.checkToken, requireStaff, RecipeController.getRecipes);

// Tạo mới (Staff)
router.post('/', JwtUtil.checkToken, requireStaff, uploadMixed.fields([
    { name: "image", maxCount: 10 },
    { name: "video", maxCount: 1 }
]), RecipeController.addNewRecipe);

// Cập nhật theo ID (Staff)
router.put('/:id', JwtUtil.checkToken, requireStaff, uploadMixed.fields([
    { name: "image", maxCount: 10 },
    { name: "video", maxCount: 1 }
]), RecipeController.updateRecipe);

// Duyệt / Từ chối nhanh công thức (Staff)
router.patch('/:id/status', JwtUtil.checkToken, requireStaff, RecipeController.moderateRecipe);

// Xoá theo ID (Chỉ Administrator)
router.delete('/:id', JwtUtil.checkToken, requireStaff, requireAdminOnly, RecipeController.deleteRecipe);

module.exports = router;
