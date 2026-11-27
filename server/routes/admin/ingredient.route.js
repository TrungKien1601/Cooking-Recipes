const express = require('express');
const router = express.Router();
const IngredientController = require('../../controllers/admin/ingredient.controller');

const JwtUtil = require('../../utils/JwtUtils');
const { requireStaff, requireAdminOnly } = require('../../middlewares/adminAuth');

router.get('/', JwtUtil.checkToken, requireStaff, IngredientController.getAndFilterIngredients);
router.post('/', JwtUtil.checkToken, requireStaff, IngredientController.createNewIngredient);
router.put('/:id', JwtUtil.checkToken, requireStaff, IngredientController.updateIngredientById);
router.delete('/:id', JwtUtil.checkToken, requireStaff, requireAdminOnly, IngredientController.deleteIngredientById);

module.exports = router;
