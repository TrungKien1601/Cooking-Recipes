// File: server/controllers/user/util.controller.js
const utilService = require('../../services/user/util.service');
const { generateUploadSignature } = require('../../config/cloudinary');

const utilController = {
    searchImage: async (req, res) => {
        try {
            const { query } = req.query;

            if (!query) {
                return res.status(400).json({ 
                    success: false, 
                    message: "Vui lòng gửi từ khóa (query)" 
                });
            }

            const imageUrl = await utilService.findImageFromGoogle(query);

            return res.status(200).json({
                success: true,
                data: imageUrl
            });

        } catch (error) {
            console.error("Controller Error:", error);
            return res.status(500).json({ 
                success: false, 
                message: "Lỗi Server nội bộ" 
            });
        }
    },

    /**
     * Cấp chữ ký Upload trực tiếp lên Cloudinary (dành cho App Flutter / Web Admin khi upload video nặng)
     * GET /api/utils/cloudinary-signature?folder=cooking-recipes/videos&resourceType=video
     */
    getCloudinarySignature: async (req, res) => {
        try {
            const allowedTypes = ['image', 'video', 'auto'];
            const resourceType = allowedTypes.includes(req.query.resourceType)
                ? req.query.resourceType
                : 'video';

            // Chỉ cho phép upload vào các thư mục con của cooking-recipes
            const rawFolder = (req.query.folder || '').trim();
            const folder = rawFolder.startsWith('cooking-recipes/')
                ? rawFolder
                : (resourceType === 'video' ? 'cooking-recipes/videos' : 'cooking-recipes/images');

            const signatureData = generateUploadSignature({ folder, resourceType });
            if (!signatureData) {
                return res.status(503).json({
                    success: false,
                    message: "Cloudinary chưa được cấu hình trên server (.env)."
                });
            }

            return res.status(200).json({
                success: true,
                data: signatureData
            });
        } catch (error) {
            console.error("Cloudinary Signature Error:", error);
            return res.status(500).json({
                success: false,
                message: "Không thể tạo chữ ký upload Cloudinary"
            });
        }
    }
};

module.exports = utilController;
