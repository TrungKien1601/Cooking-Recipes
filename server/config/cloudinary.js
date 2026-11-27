/**
 * ============================================================================
 * CẤU HÌNH & TIỆN ÍCH LƯU TRỮ CLOUDINARY (ẢNH + VIDEO)
 * ============================================================================
 * Hệ thống hỗ trợ chế độ Hybrid thông minh:
 *  1. Khi đã điền đủ 3 biến CLOUDINARY_* trong file .env:
 *     - Tự động upload Ảnh & Video lên Cloudinary CDN.
 *     - Tự động tối ưu dung lượng ảnh (max width 1280px, quality: auto, format: auto -> WebP/AVIF).
 *     - Trả về link HTTPS (https://res.cloudinary.com/...) lưu vào MongoDB.
 *     - Tự động xóa file tạm trên ổ đĩa server và tự xóa file cũ trên Cloudinary khi sửa/xóa bài.
 *
 *  2. Khi CHƯA cấu hình Cloudinary trong .env:
 *     - Tự động fallback về lưu cục bộ (public/uploads/ và public/videos/) để server không bị lỗi.
 * ============================================================================
 */

const cloudinary = require('cloudinary').v2;
const fs = require('fs').promises;
const path = require('path');

// Đọc thông tin cấu hình từ biến môi trường (.env)
const CLOUD_NAME = (process.env.CLOUDINARY_CLOUD_NAME || '').trim();
const API_KEY = (process.env.CLOUDINARY_API_KEY || '').trim();
const API_SECRET = (process.env.CLOUDINARY_API_SECRET || '').trim();

const PLACEHOLDERS = ['your_cloud_name', 'your_api_key', 'your_api_secret'];

/**
 * Kiểm tra xem server đã được cấu hình Cloudinary hợp lệ chưa
 */
const isCloudinaryConfigured = () => {
    return Boolean(
        CLOUD_NAME &&
        API_KEY &&
        API_SECRET &&
        !PLACEHOLDERS.includes(CLOUD_NAME) &&
        !PLACEHOLDERS.includes(API_KEY) &&
        !PLACEHOLDERS.includes(API_SECRET)
    );
};

// Chỉ kích hoạt SDK Cloudinary khi có đủ credentials
if (isCloudinaryConfigured()) {
    cloudinary.config({
        cloud_name: CLOUD_NAME,
        api_key: API_KEY,
        api_secret: API_SECRET,
        secure: true, // Luôn trả về URL https://
    });
}

/**
 * Chuẩn hóa đường dẫn file cục bộ (VD: 'public\uploads\a.jpg' -> 'uploads/a.jpg')
 */
const toLocalWebPath = (file) => {
    if (!file || !file.path) return undefined;
    const normalized = file.path.replace(/\\/g, '/');
    return normalized.startsWith('public/') ? normalized.replace(/^public\//, '') : normalized;
};

/**
 * Xóa an toàn file tạm trên ổ đĩa local
 */
const safeUnlinkLocal = async (filePath) => {
    if (!filePath) return;
    await fs.unlink(filePath).catch(() => {});
};

/**
 * Upload file (từ đường dẫn tạm trên đĩa hoặc Buffer trong RAM) lên Cloudinary
 * @param {Object} file - Object req.file của Multer
 * @param {Object} options - { folder, resourceType }
 */
const uploadMediaToCloudinary = async (file, options = {}) => {
    const isVideo = file.mimetype?.startsWith('video/');
    const resourceType = options.resourceType || (isVideo ? 'video' : 'image');
    const folder = options.folder || (isVideo ? 'cooking-recipes/videos' : 'cooking-recipes/images');

    const uploadOptions = {
        folder,
        resource_type: resourceType,
        use_filename: true,
        unique_filename: true,
    };

    // Tự động tối ưu dung lượng & kích thước cho ảnh (giảm 70-80% dung lượng tải về App)
    if (resourceType === 'image') {
        uploadOptions.transformation = [
            { width: 1280, crop: 'limit' },
            { quality: 'auto', fetch_format: 'auto' },
        ];
    }

    // Trường hợp 1: Multer lưu tạm ra đĩa (diskStorage) -> Upload từ file.path rồi xóa file tạm
    if (file.path) {
        const result = await cloudinary.uploader.upload(file.path, uploadOptions);
        await safeUnlinkLocal(file.path);
        return {
            url: result.secure_url,
            publicId: result.public_id,
            resourceType,
        };
    }

    // Trường hợp 2: Multer giữ trong RAM (memoryStorage) -> Upload qua stream
    if (file.buffer) {
        const result = await new Promise((resolve, reject) => {
            const stream = cloudinary.uploader.upload_stream(uploadOptions, (err, res) => {
                if (err) return reject(err);
                resolve(res);
            });
            stream.end(file.buffer);
        });
        return {
            url: result.secure_url,
            publicId: result.public_id,
            resourceType,
        };
    }

    throw new Error('File upload không hợp lệ (thiếu cả path và buffer).');
};

/**
 * Hàm chính dùng trong các Controller:
 * - Nếu đã cấu hình Cloudinary -> Upload lên Cloudinary và trả về link HTTPS.
 * - Nếu chưa cấu hình -> Trả về đường dẫn local ('uploads/...' hoặc 'videos/...') như cũ.
 */
const resolveUploadedMediaPath = async (file, options = {}) => {
    if (!file) return undefined;

    if (!isCloudinaryConfigured()) {
        return toLocalWebPath(file);
    }

    try {
        const uploaded = await uploadMediaToCloudinary(file, options);
        return uploaded.url;
    } catch (error) {
        console.error('⚠️ Lỗi upload lên Cloudinary:', error.message);
        // Nếu vẫn còn file lưu ở ổ đĩa local thì fallback để tránh mất ảnh của người dùng
        if (file.path) {
            return toLocalWebPath(file);
        }
        throw error;
    }
};

/**
 * Tách public_id và resource_type từ URL Cloudinary để phục vụ việc xóa file cũ
 * VD: https://res.cloudinary.com/demo/image/upload/v17000000/cooking-recipes/recipes/pho_bo.webp
 *  -> { publicId: 'cooking-recipes/recipes/pho_bo', resourceType: 'image' }
 */
const parseCloudinaryUrl = (url) => {
    if (!url || !url.includes('res.cloudinary.com')) return null;

    const match = url.match(/\/(image|video|raw)\/upload\/(?:v\d+\/)?(.+?)(?:\.[^.\/?#]+)?(?:[?#].*)?$/);
    if (!match) return null;

    return {
        resourceType: match[1],
        publicId: match[2],
    };
};

/**
 * Xóa media cũ khi cập nhật ảnh/video mới hoặc khi xóa bài viết:
 * - Tự nhận diện link Cloudinary để xóa trên Cloud.
 * - Hoặc xóa file trong thư mục public/ nếu là đường dẫn local cũ.
 */
const deleteMediaAsset = async (mediaPathOrUrl) => {
    if (!mediaPathOrUrl || mediaPathOrUrl === 'uploads/default.png') return;

    // 1. Xử lý nếu là URL Cloudinary
    if (mediaPathOrUrl.includes('res.cloudinary.com')) {
        if (!isCloudinaryConfigured()) return;
        const parsed = parseCloudinaryUrl(mediaPathOrUrl);
        if (!parsed) return;

        await cloudinary.uploader
            .destroy(parsed.publicId, { resource_type: parsed.resourceType })
            .catch((err) => console.warn('⚠️ Không thể xóa file trên Cloudinary:', err.message));
        return;
    }

    // 2. Bỏ qua nếu là URL mạng bên ngoài khác (Unsplash, Google, ...)
    if (mediaPathOrUrl.startsWith('http')) return;

    // 3. Xóa file cục bộ trong thư mục server/public/
    const cleanRelative = mediaPathOrUrl.replace(/^\/+/, '').replace(/^public\//, '');
    const fullPath = path.join(__dirname, '../public', cleanRelative);
    await safeUnlinkLocal(fullPath);
};

/**
 * Tạo chữ ký bảo mật (Signed Upload Signature) để App Flutter / Admin Web
 * upload video/ảnh dung lượng lớn TRỰC TIẾP lên Cloudinary (không đi vòng qua server Node.js).
 */
const generateUploadSignature = ({ folder = 'cooking-recipes/videos', resourceType = 'video' } = {}) => {
    if (!isCloudinaryConfigured()) {
        return null;
    }

    const timestamp = Math.round(Date.now() / 1000);
    const paramsToSign = {
        timestamp,
        folder,
    };

    const signature = cloudinary.utils.api_sign_request(paramsToSign, API_SECRET);

    return {
        signature,
        timestamp,
        apiKey: API_KEY,
        cloudName: CLOUD_NAME,
        folder,
        resourceType,
        uploadUrl: `https://api.cloudinary.com/v1_1/${CLOUD_NAME}/${resourceType}/upload`,
    };
};

module.exports = {
    cloudinary,
    isCloudinaryConfigured,
    uploadMediaToCloudinary,
    resolveUploadedMediaPath,
    deleteMediaAsset,
    generateUploadSignature,
};
