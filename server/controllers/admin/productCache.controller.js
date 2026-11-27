const ProductCacheService = require('../../services/admin/productCache.service');
const ActivityLogService = require('../../services/admin/actlog.service');

const getProductCaches = async (req, res) => {
    try {
        const { page = 1, limit = 15, search = '', source = 'ALL' } = req.query;
        const result = await ProductCacheService.selectPaginated({ page, limit, search, source });
        return res.status(200).json({
            success: true,
            message: "Lấy danh sách cache mã vạch thành công",
            items: result.items,
            pagination: result.pagination
        });
    } catch (err) {
        console.error("Lỗi lấy ProductCache:", err);
        return res.status(500).json({ success: false, message: "Lỗi server", error: err.message });
    }
};

const createProductCache = async (req, res) => {
    try {
        const user = req.adminUser;
        const { barcode, name, category, image_url, unit, storage, description, nutrients } = req.body;

        if (!barcode || !name) {
            return res.status(400).json({ success: false, message: "Mã vạch và tên sản phẩm là bắt buộc" });
        }

        const created = await ProductCacheService.createProduct({
            barcode: barcode.trim(),
            name: name.trim(),
            category: category || 'Khác',
            image_url: image_url || '',
            unit: unit || 'cái',
            storage: storage || 'Tủ bếp',
            description: description || '',
            nutrients: {
                calories: Number(nutrients?.calories) || 0,
                fat: Number(nutrients?.fat) || 0,
                carbs: Number(nutrients?.carbs) || 0,
                protein: Number(nutrients?.protein) || 0,
            },
            source: 'Admin'
        });

        ActivityLogService.createLog({
            adminId: user._id,
            adminName: user.username,
            adminRole: user.role.roleName,
            adminEmail: user.email,
            action: "CREATE",
            targetCollection: 'ProductCache',
            targetId: created._id,
            targetName: `${created.name} (${created.barcode})`,
            description: `${user.role.roleName} ${user.username} đã thêm mã vạch ${created.barcode} (${created.name})`,
            req
        });

        return res.status(201).json({ success: true, message: "Thêm sản phẩm mã vạch thành công", item: created });
    } catch (err) {
        if (err.code === 11000) {
            return res.status(400).json({ success: false, message: "Mã vạch này đã tồn tại trong hệ thống" });
        }
        console.error("Lỗi tạo ProductCache:", err);
        return res.status(500).json({ success: false, message: "Lỗi khi tạo dữ liệu", error: err.message });
    }
};

const updateProductCache = async (req, res) => {
    try {
        const user = req.adminUser;
        const { id } = req.params;
        const { barcode, name, category, image_url, unit, storage, description, nutrients, source } = req.body;

        if (!barcode || !name) {
            return res.status(400).json({ success: false, message: "Mã vạch và tên sản phẩm là bắt buộc" });
        }

        const updated = await ProductCacheService.updateProductById(id, {
            barcode: barcode.trim(),
            name: name.trim(),
            category: category || 'Khác',
            image_url: image_url || '',
            unit: unit || 'cái',
            storage: storage || 'Tủ bếp',
            description: description || '',
            nutrients: {
                calories: Number(nutrients?.calories) || 0,
                fat: Number(nutrients?.fat) || 0,
                carbs: Number(nutrients?.carbs) || 0,
                protein: Number(nutrients?.protein) || 0,
            },
            ...(source ? { source } : {})
        });

        if (!updated) {
            return res.status(404).json({ success: false, message: "Không tìm thấy dữ liệu mã vạch" });
        }

        ActivityLogService.createLog({
            adminId: user._id,
            adminName: user.username,
            adminRole: user.role.roleName,
            adminEmail: user.email,
            action: "UPDATE",
            targetCollection: 'ProductCache',
            targetId: updated._id,
            targetName: `${updated.name} (${updated.barcode})`,
            description: `${user.role.roleName} ${user.username} đã cập nhật thông tin mã vạch ${updated.barcode}`,
            req
        });

        return res.status(200).json({ success: true, message: "Cập nhật thành công", item: updated });
    } catch (err) {
        if (err.code === 11000) {
            return res.status(400).json({ success: false, message: "Mã vạch bị trùng với bản ghi khác" });
        }
        console.error("Lỗi cập nhật ProductCache:", err);
        return res.status(500).json({ success: false, message: "Lỗi khi cập nhật", error: err.message });
    }
};

const deleteProductCache = async (req, res) => {
    try {
        const user = req.adminUser;
        const { id } = req.params;
        const deleted = await ProductCacheService.deleteProductById(id);

        if (!deleted) {
            return res.status(404).json({ success: false, message: "Không tìm thấy dữ liệu mã vạch" });
        }

        ActivityLogService.createLog({
            adminId: user._id,
            adminName: user.username,
            adminRole: user.role.roleName,
            adminEmail: user.email,
            action: "DELETE",
            targetCollection: 'ProductCache',
            targetId: deleted._id,
            targetName: `${deleted.name} (${deleted.barcode})`,
            description: `${user.role.roleName} ${user.username} đã xóa cache mã vạch ${deleted.barcode}`,
            req
        });

        return res.status(200).json({ success: true, message: "Xóa thành công" });
    } catch (err) {
        console.error("Lỗi xóa ProductCache:", err);
        return res.status(500).json({ success: false, message: "Lỗi khi xóa", error: err.message });
    }
};

module.exports = {
    getProductCaches,
    createProductCache,
    updateProductCache,
    deleteProductCache
};
