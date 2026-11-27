// File: server/routes/user/util.route.js
const express = require('express');
const router = express.Router();
const utilController = require('../../controllers/user/util.controller');
const JwtUtil = require('../../utils/JwtUtils');

// Tìm kiếm ảnh tham khảo
router.get('/search-image', utilController.searchImage);

// Lấy chữ ký upload trực tiếp lên Cloudinary (yêu cầu đăng nhập)
router.get('/cloudinary-signature', JwtUtil.checkToken, utilController.getCloudinarySignature);

module.exports = router;
