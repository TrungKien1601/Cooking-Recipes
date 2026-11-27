const express = require('express');
const router = express.Router();
const ProductCacheController = require('../../controllers/admin/productCache.controller');

const JwtUtil = require('../../utils/JwtUtils');
const { requireStaff, requireAdminOnly } = require('../../middlewares/adminAuth');

router.get('/', JwtUtil.checkToken, requireStaff, ProductCacheController.getProductCaches);
router.post('/', JwtUtil.checkToken, requireStaff, ProductCacheController.createProductCache);
router.put('/:id', JwtUtil.checkToken, requireStaff, ProductCacheController.updateProductCache);
router.delete('/:id', JwtUtil.checkToken, requireStaff, requireAdminOnly, ProductCacheController.deleteProductCache);

module.exports = router;
