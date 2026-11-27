const express = require('express');
const router = express.Router();
const ActivityLogController = require('../../controllers/admin/activitylog.controller');

const JwtUtil = require('../../utils/JwtUtils');
const { requireStaff } = require('../../middlewares/adminAuth');

router.get('/', JwtUtil.checkToken, requireStaff, ActivityLogController.getActLogs);

module.exports = router;
