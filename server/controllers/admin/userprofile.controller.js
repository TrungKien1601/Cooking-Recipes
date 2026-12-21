const UserProfileService = require('../../services/admin/userprofile.service');
const ActivityLogService = require('../../services/admin/actlog.service');

const getAndFilterUser = async (req, res) => {
    try {
        const { page, limit, search, filters } = req.query;
        const parsedFilters = filters
            ? (Array.isArray(filters) ? filters : filters.split(',').filter(Boolean))
            : [];

        const result = await UserProfileService.selectAll({
            page,
            limit,
            search,
            filters: parsedFilters
        });

        if (page) {
            return res.status(200).json({
                success: true,
                message: "Lấy dữ liệu thành công",
                userProfiles: result.items,
                pagination: result.pagination
            });
        }

        return res.status(200).json({
            success: true,
            message: "Lấy dữ liệu thành công",
            userProfiles: result || []
        });
    } catch (err) {
        console.error("Lỗi khi truy vấn dữ liệu", err);
        return res.status(500).json({ success: false, message: "Có lỗi ở phía server" });
    }
};

const changeUserRole = async (req, res) => {
    try {
        const user = req.adminUser;
        const _id = req.params.id;
        const role = Number(req.body.role);

        if (!role || (role !== 2 && role !== 3)) {
            return res.status(400).json({ success: false, message: "Role chỉ hợp lệ với Moderator (2) hoặc User (3)" });
        }

        const existingProfile = await UserProfileService.selectProfileById(_id);
        if (!existingProfile || !existingProfile.user) {
            return res.status(404).json({ success: false, message: "Người dùng không tồn tại" });
        }

        const targetRoleId = typeof existingProfile.user.role === 'object'
            ? existingProfile.user.role._id
            : existingProfile.user.role;

        if (String(existingProfile.user._id) === String(user._id)) {
            return res.status(400).json({ success: false, message: "Không thể tự thay đổi vai trò của chính mình" });
        }

        if (targetRoleId === 1) {
            return res.status(403).json({ success: false, message: "Không thể thay đổi vai trò của Administrator" });
        }

        const result = await UserProfileService.changeUserRoleById(_id, role);

        ActivityLogService.createLog({
            adminId: req.decoded._id,
            adminName: user.username,
            adminRole: user.role.roleName,
            adminEmail: user.email,
            action: "UPDATE",
            targetCollection: 'User',
            targetId: result._id,
            targetName: result.user?.username,
            description: `${user.role.roleName} ${user.username} đã cập nhật role cho người dùng ${result.user?.username} có id là ${result._id}`,
            req: req
        });

        return res.status(200).json({ success: true, message: "Cập nhật role thành công", profile: result });
    } catch (err) {
        console.error("Có lỗi xảy ra trong quá trình cập nhật", err);
        return res.status(500).json({ success: false, message: "Có lỗi xảy ra trong quá trình cập nhật role", error: err.message });
    }
};

const toggleBlockUser = async (req, res) => {
    try {
        const user = req.adminUser;
        const _id = req.params.id;
        const { isBlocked, reason } = req.body;

        const existingProfile = await UserProfileService.selectProfileById(_id);
        if (!existingProfile || !existingProfile.user) {
            return res.status(404).json({ success: false, message: "Người dùng không tồn tại" });
        }

        const targetRoleId = typeof existingProfile.user.role === 'object'
            ? existingProfile.user.role._id
            : existingProfile.user.role;

        if (String(existingProfile.user._id) === String(user._id)) {
            return res.status(400).json({ success: false, message: "Không thể tự khóa tài khoản của chính mình" });
        }

        if (targetRoleId === 1) {
            return res.status(403).json({ success: false, message: "Không thể khóa tài khoản Administrator" });
        }

        const cleanReason = typeof reason === 'string' ? reason.trim() : '';
        if (isBlocked && !cleanReason) {
            return res.status(400).json({ success: false, message: "Vui lòng nhập lý do khóa tài khoản" });
        }

        const result = await UserProfileService.toggleBlockUserById(_id, Boolean(isBlocked), cleanReason);

        ActivityLogService.createLog({
            adminId: req.decoded._id,
            adminName: user.username,
            adminRole: user.role.roleName,
            adminEmail: user.email,
            action: "UPDATE",
            targetCollection: 'User',
            targetId: result._id,
            targetName: result.user?.username,
            description: `${user.role.roleName} ${user.username} đã ${isBlocked ? `khóa tài khoản ${result.user?.username} (Lý do: ${cleanReason})` : `mở khóa tài khoản ${result.user?.username}`}`,
            req: req
        });

        return res.status(200).json({
            success: true,
            message: isBlocked ? "Đã khóa tài khoản người dùng" : "Đã mở khóa tài khoản người dùng",
            profile: result
        });
    } catch (err) {
        console.error("Lỗi khóa/mở khóa tài khoản:", err);
        return res.status(500).json({ success: false, message: "Lỗi khi cập nhật trạng thái tài khoản", error: err.message });
    }
};

const changeUserPlan = async (req, res) => {
    try {
        const user = req.adminUser;
        const _id = req.params.id;
        const { plan, resetQuota = false } = req.body;

        if (!['free', 'pro'].includes(plan)) {
            return res.status(400).json({ success: false, message: "Gói tài khoản không hợp lệ (chỉ chấp nhận 'free' hoặc 'pro')" });
        }

        const existingProfile = await UserProfileService.selectProfileById(_id);
        if (!existingProfile || !existingProfile.user) {
            return res.status(404).json({ success: false, message: "Người dùng không tồn tại" });
        }

        const result = await UserProfileService.changeUserPlanById(_id, plan, Boolean(resetQuota));

        ActivityLogService.createLog({
            adminId: req.decoded._id,
            adminName: user.username,
            adminRole: user.role.roleName,
            adminEmail: user.email,
            action: "UPDATE",
            targetCollection: 'User',
            targetId: result._id,
            targetName: result.user?.username,
            description: `${user.role.roleName} ${user.username} đã chuyển gói tài khoản của ${result.user?.username} sang ${plan.toUpperCase()}`,
            req: req
        });

        return res.status(200).json({
            success: true,
            message: plan === 'pro' ? "Đã nâng cấp tài khoản lên Pro" : "Đã chuyển tài khoản về gói Free",
            profile: result
        });
    } catch (err) {
        console.error("Lỗi cập nhật gói tài khoản:", err);
        return res.status(500).json({ success: false, message: "Lỗi khi cập nhật gói tài khoản", error: err.message });
    }
};

module.exports = { getAndFilterUser, changeUserRole, toggleBlockUser, changeUserPlan };
