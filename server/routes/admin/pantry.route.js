const express = require('express');
const router = express.Router();
const PantryController = require('../../controllers/admin/pantry.controller');

const JwtUtil = require('../../utils/JwtUtils');
const { requireStaff, requireAdminOnly } = require('../../middlewares/adminAuth');

router.get('/', JwtUtil.checkToken, requireStaff, PantryController.getPantryStats);
router.get('/user/:userId', JwtUtil.checkToken, requireStaff, PantryController.getPantryDetailsByUser);
router.delete('/:id', JwtUtil.checkToken, requireStaff, requireAdminOnly, PantryController.deletePantryItem);

module.exports = router;
