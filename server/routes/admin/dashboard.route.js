const express = require('express');
const router = express.Router();
const DashboardController = require('../../controllers/admin/dashboard.controller');
const JwtUtil = require('../../utils/JwtUtils');
const { requireStaff } = require('../../middlewares/adminAuth');

router.get('/stats', JwtUtil.checkToken, requireStaff, DashboardController.getStatisticalCounts);
router.get('/chart', JwtUtil.checkToken, requireStaff, DashboardController.getChartData);

module.exports = router;
