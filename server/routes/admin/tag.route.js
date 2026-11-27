const express = require('express');
const router = express.Router();
const TagController = require('../../controllers/admin/tag.controller');

const JwtUtil = require('../../utils/JwtUtils');
const { requireStaff, requireAdminOnly } = require('../../middlewares/adminAuth');

router.get('/', JwtUtil.checkToken, requireStaff, TagController.getTags);
router.post('/', JwtUtil.checkToken, requireStaff, TagController.addNewTag);
router.put('/:id', JwtUtil.checkToken, requireStaff, TagController.updateTagById);
router.delete('/:id', JwtUtil.checkToken, requireStaff, requireAdminOnly, TagController.deleteTagById);

module.exports = router;
