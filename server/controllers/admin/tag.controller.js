const TagService = require('../../services/admin/tag.service');
const ActivityLogService = require('../../services/admin/actlog.service');

const getTags = async (req, res) => {
    try {
        const result = await TagService.selectAll();
        return res.status(200).json({
            success: true,
            message: "Lấy thành công",
            tags: result || []
        });
    } catch (err) {
        console.error("Lỗi khi truy vấn dữ liệu", err);
        return res.status(500).json({ success: false, message: "Có lỗi xảy ra trong quá trình truy vấn dữ liệu", error: err.message });
    }
};

const addNewTag = async (req, res) => {
    try {
        const user = req.adminUser;
        const name = req.body.name?.trim();
        const type = req.body.type;
        const order = Number.isFinite(Number(req.body.order)) ? Number(req.body.order) : 0;

        if (!name || !type) {
            return res.status(400).json({ success: false, message: "Vui lòng nhập đầy đủ tên thẻ và loại thẻ" });
        }

        const result = await TagService.createTag({ name, type, order });

        ActivityLogService.createLog({
            adminId: req.decoded._id,
            adminName: user.username,
            adminRole: user.role.roleName,
            adminEmail: user.email,
            action: "CREATE",
            targetCollection: 'Tag',
            targetId: result._id,
            targetName: result.name,
            description: `${user.role.roleName} ${user.username} đã tạo thẻ mới ${result.name} có id là ${result._id}`,
            req: req
        });

        return res.status(201).json({ success: true, message: "Thêm thẻ mới thành công", tag: result });
    } catch (err) {
        console.error("Lỗi khi lưu thẻ", err);
        return res.status(500).json({ success: false, message: "Có lỗi xảy ra trong quá trình lưu thẻ", error: err.message });
    }
};

const updateTagById = async (req, res) => {
    try {
        const user = req.adminUser;
        const tag_id = req.params.id;
        const tag_name = req.body.name?.trim();
        const tag_type = req.body.type;
        const updatePayload = { name: tag_name, type: tag_type };
        if (req.body.order !== undefined && Number.isFinite(Number(req.body.order))) {
            updatePayload.order = Number(req.body.order);
        }

        if (!tag_name || !tag_type) {
            return res.status(400).json({ success: false, message: "Vui lòng nhập đầy đủ tên thẻ và loại thẻ" });
        }

        const updatedTag = await TagService.updateTagById(tag_id, updatePayload);
        if (!updatedTag) return res.status(404).json({ success: false, message: "Thẻ không tồn tại" });

        ActivityLogService.createLog({
            adminId: req.decoded._id,
            adminName: user.username,
            adminRole: user.role.roleName,
            adminEmail: user.email,
            action: "UPDATE",
            targetCollection: 'Tag',
            targetId: updatedTag._id,
            targetName: updatedTag.name,
            description: `${user.role.roleName} ${user.username} đã cập nhật thông tin thẻ ${updatedTag.name} có id là ${updatedTag._id}`,
            req: req
        });

        return res.status(200).json({ success: true, message: "Cập nhật dữ liệu thành công", tag: updatedTag });
    } catch (err) {
        console.error("Có lỗi xảy ra trong quá trình cập nhật", err);
        return res.status(500).json({ success: false, message: "Có lỗi xảy ra trong quá trình cập nhật thẻ", error: err.message });
    }
};

const deleteTagById = async (req, res) => {
    try {
        const user = req.adminUser;
        const tag_id = req.params.id;

        const deletedTag = await TagService.deleteTagById(tag_id);
        if (!deletedTag) return res.status(404).json({ success: false, message: "Thẻ không tồn tại" });

        ActivityLogService.createLog({
            adminId: req.decoded._id,
            adminName: user.username,
            adminRole: user.role.roleName,
            adminEmail: user.email,
            action: "DELETE",
            targetCollection: 'Tag',
            targetId: deletedTag._id,
            targetName: deletedTag.name,
            description: `${user.role.roleName} ${user.username} đã xoá thông tin thẻ ${deletedTag.name} có id là ${deletedTag._id}`,
            req: req
        });

        return res.status(200).json({ success: true, message: "Xoá dữ liệu thành công", tag: deletedTag });
    } catch (err) {
        console.error("Có lỗi xảy ra trong quá trình xoá", err);
        return res.status(500).json({ success: false, message: "Có lỗi xảy ra trong quá trình xoá thẻ", error: err.message });
    }
};

module.exports = { getTags, addNewTag, updateTagById, deleteTagById };
