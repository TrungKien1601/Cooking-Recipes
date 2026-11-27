const express = require('express');
const router = express.Router();
const AdminController = require('../../controllers/admin/admin.controller');

const JwtUtil = require('../../utils/JwtUtils');
const { requireStaff } = require('../../middlewares/adminAuth');
const { authLimiter } = require('../../middlewares/rateLimiter');
const { uploadImage } = require('../../config/multer');

// Đăng nhập & Quên mật khẩu (có Rate Limit chống brute-force)
router.post('/signin', authLimiter, AdminController.sigin);
router.post('/send-otp', authLimiter, AdminController.sentOtp);
router.post('/verify-otp', authLimiter, AdminController.verifyOtp);
router.put('/reset-password', authLimiter, AdminController.resetPassword);

// Các route yêu cầu Token + quyền Staff (Admin/Moderator)
router.get('/token', JwtUtil.checkToken, requireStaff, AdminController.checkToken);
router.get('/auth/me', JwtUtil.checkToken, requireStaff, AdminController.authMe);
router.put('/update-user', JwtUtil.checkToken, requireStaff, AdminController.updateUser);
router.put('/upload-avatar', JwtUtil.checkToken, requireStaff, uploadImage.single('image'), AdminController.uploadAvatar);

module.exports = router;
