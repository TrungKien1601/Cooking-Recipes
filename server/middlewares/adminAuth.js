const AdminService = require('../services/admin/admin.service');

/**
 * Middleware kiểm tra quyền Staff (Administrator: 1 hoặc Moderator: 2).
 * Phải chạy sau JwtUtil.checkToken.
 */
const requireStaff = async (req, res, next) => {
    try {
        if (!req.decoded?._id) {
            return res.status(401).json({
                success: false,
                message: 'Chưa xác thực danh tính.'
            });
        }

        const user = await AdminService.selectById(req.decoded._id);
        if (!user || !user.role) {
            return res.status(401).json({
                success: false,
                message: 'Tài khoản không tồn tại hoặc đã bị vô hiệu hóa.'
            });
        }

        const roleId = typeof user.role === 'object' ? user.role._id : user.role;
        if (roleId !== 1 && roleId !== 2) {
            return res.status(403).json({
                success: false,
                message: 'Bạn không có quyền thực hiện hành động này.'
            });
        }

        if (user.isBlocked) {
            return res.status(403).json({
                success: false,
                message: `Tài khoản của bạn đã bị khóa.${user.blockedReason ? ' Lý do: ' + user.blockedReason : ''}`
            });
        }

        req.adminUser = user;
        next();
    } catch (err) {
        console.error('Admin Auth Middleware Error:', err.message);
        return res.status(500).json({
            success: false,
            message: 'Lỗi xác thực quyền truy cập.'
        });
    }
};

/**
 * Middleware chỉ cho phép Administrator (role _id === 1).
 * Dùng cho các hành động xóa dữ liệu hoặc thay đổi vai trò người dùng.
 */
const requireAdminOnly = (req, res, next) => {
    const user = req.adminUser;
    const roleId = user?.role && typeof user.role === 'object' ? user.role._id : user?.role;

    if (roleId !== 1) {
        return res.status(403).json({
            success: false,
            message: 'Chỉ Administrator mới có quyền thực hiện thao tác này.'
        });
    }
    next();
};

module.exports = {
    requireStaff,
    requireAdminOnly
};
