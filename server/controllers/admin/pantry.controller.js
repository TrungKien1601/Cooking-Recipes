const PantryService = require('../../services/admin/pantry.service');
const ActivityLogService = require('../../services/admin/actlog.service');

const getPantryStats = async (req, res) => {
    try {
        const result = await PantryService.getPantryStatistics();
        return res.status(200).json({
            success: true,
            message: "Lấy thống kê thành công",
            data: result || []
        });
    } catch (err) {
        console.error("Lỗi khi lấy thống kê pantry", err);
        return res.status(500).json({ success: false, message: "Lỗi server", error: err.message });
    }
};

const getPantryDetailsByUser = async (req, res) => {
    try {
        const userId = req.params.userId;
        const items = await PantryService.getPantryItemsByUserId(userId);
        return res.status(200).json({
            success: true,
            message: "Lấy chi tiết thành công",
            items: items || []
        });
    } catch (err) {
        console.error("Lỗi khi lấy chi tiết", err);
        return res.status(500).json({ success: false, message: "Lỗi server", error: err.message });
    }
};

const deletePantryItem = async (req, res) => {
    try {
        const user = req.adminUser;
        const itemId = req.params.id;
        const deletedItem = await PantryService.deletePantryItemById(itemId);

        if (!deletedItem) {
            return res.status(404).json({ success: false, message: "Sản phẩm không tồn tại" });
        }

        ActivityLogService.createLog({
            adminId: user._id,
            adminName: user.username,
            adminRole: user.role.roleName,
            adminEmail: user.email,
            action: "DELETE",
            targetCollection: 'PantryItem',
            targetId: deletedItem._id,
            targetName: deletedItem.name,
            description: `${user.role.roleName} ${user.username} đã xoá thực phẩm: ${deletedItem.name} (User ID: ${deletedItem.user})`,
            req: req
        });

        return res.status(200).json({ success: true, message: "Xoá thành công", item: deletedItem });
    } catch (err) {
        console.error("Lỗi khi xoá pantry item", err);
        return res.status(500).json({ success: false, message: "Lỗi server", error: err.message });
    }
};

module.exports = { getPantryStats, getPantryDetailsByUser, deletePantryItem };
