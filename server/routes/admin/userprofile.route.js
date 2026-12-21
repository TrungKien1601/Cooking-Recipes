const express = require('express');
const router = express.Router();
const UserProfileController = require('../../controllers/admin/userprofile.controller');

const JwtUtil = require('../../utils/JwtUtils');
const { requireStaff, requireAdminOnly } = require('../../middlewares/adminAuth');

router.get('/', JwtUtil.checkToken, requireStaff, UserProfileController.getAndFilterUser);
router.put('/change-role/:id', JwtUtil.checkToken, requireStaff, requireAdminOnly, UserProfileController.changeUserRole);
router.patch('/toggle-block/:id', JwtUtil.checkToken, requireStaff, requireAdminOnly, UserProfileController.toggleBlockUser);
router.patch('/change-plan/:id', JwtUtil.checkToken, requireStaff, requireAdminOnly, UserProfileController.changeUserPlan);

module.exports = router;
