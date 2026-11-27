const express = require('express');
const router = express.Router();
const NotiController = require('../../controllers/admin/notification.controller');
const JwtUtil = require('../../utils/JwtUtils');
const { requireStaff } = require('../../middlewares/adminAuth');

router.get('/', JwtUtil.checkToken, requireStaff, NotiController.getList);
router.put('/read', JwtUtil.checkToken, requireStaff, NotiController.markRead);
router.put('/:id/read', JwtUtil.checkToken, requireStaff, NotiController.markOneRead);

module.exports = router;
