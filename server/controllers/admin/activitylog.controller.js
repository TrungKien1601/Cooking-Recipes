const ActivityLogService = require('../../services/admin/actlog.service');

const getActLogs = async (req, res) => {
    try {
        const { page, limit, search, roles, actions } = req.query;
        const parsedRoles = roles ? (Array.isArray(roles) ? roles : roles.split(',').filter(Boolean)) : [];
        const parsedActions = actions ? (Array.isArray(actions) ? actions : actions.split(',').filter(Boolean)) : [];

        const result = await ActivityLogService.selectAll({
            page,
            limit,
            search,
            roles: parsedRoles,
            actions: parsedActions
        });

        if (page) {
            return res.status(200).json({
                success: true,
                message: "Lấy thành công",
                actlogs: result.items,
                pagination: result.pagination
            });
        }

        return res.status(200).json({
            success: true,
            message: "Lấy thành công",
            actlogs: result || []
        });
    } catch (err) {
        console.error("Lỗi khi truy vấn dữ liệu", err);
        return res.status(500).json({ success: false, message: "Có lỗi xảy ra trong quá trình truy vấn dữ liệu", error: err.message });
    }
};

module.exports = { getActLogs };
