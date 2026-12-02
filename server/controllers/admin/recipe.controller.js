const RecipeService = require('../../services/admin/recipe.service');
const ActivityLogService = require('../../services/admin/actlog.service');
const NotificationService = require('../../services/admin/notification.service');
const UserNotification = require('../../models/Notification');
const { resolveUploadedMediaPath, deleteMediaAsset } = require('../../config/cloudinary');
const { normalizeRecipeStatus } = require('../../utils/i18n');

const VALID_STATUSES = ['Chờ duyệt', 'Đã duyệt', 'Từ chối'];

const parseJSON = (data) => {
    try {
        if (!data) return undefined;
        return typeof data === 'string' ? JSON.parse(data) : data;
    } catch (e) {
        console.error("Lỗi parse JSON:", e.message);
        return [];
    }
};

/**
 * Gửi thông báo ngược về cho tác giả công thức trên App Mobile khi Admin duyệt / từ chối / xóa bài.
 */
const notifyRecipeAuthor = async ({ authorId, recipeId, recipeName, status, reason }) => {
    if (!authorId) return;
    const recipient = authorId._id || authorId;

    let title = '';
    let message = '';
    let type = status;
    let targetId = recipeId || null;

    if (status === 'Đã duyệt') {
        title = 'Công thức đã được duyệt! 🎉';
        message = `Chúc mừng! Món "${recipeName}" của bạn đã được xét duyệt và hiển thị công khai.`;
    } else if (status === 'Từ chối') {
        title = 'Công thức chưa được duyệt';
        message = reason
            ? `Món "${recipeName}" chưa đạt yêu cầu. Lý do: ${reason}`
            : `Món "${recipeName}" chưa đạt yêu cầu xét duyệt. Vui lòng kiểm tra và chỉnh sửa lại.`;
    } else if (status === 'Đã xóa') {
        title = 'Công thức đã bị gỡ bỏ';
        message = `Món "${recipeName}" của bạn đã bị quản trị viên xóa khỏi hệ thống.`;
        targetId = null;
    } else {
        return;
    }

    await UserNotification.create({
        recipient,
        title,
        message,
        type,
        targetId,
        createdAt: new Date()
    }).catch(err => console.warn('⚠️ User notification error:', err.message));
};

const getRecipes = async (req, res) => {
    try {
        const { page, limit, search, status, source } = req.query;
        const parsedStatus = status
            ? (Array.isArray(status) ? status : status.split(',').filter(Boolean)).map(
                (s) => normalizeRecipeStatus(s) || s
              )
            : [];

        const result = await RecipeService.selectAll({
            page,
            limit,
            search,
            status: parsedStatus,
            source
        });

        if (page) {
            return res.status(200).json({
                success: true,
                message: "Lấy thành công",
                recipes: result.items,
                pagination: result.pagination
            });
        }

        return res.status(200).json({
            success: true,
            message: "Lấy thành công",
            recipes: result || []
        });
    } catch (err) {
        console.error("Lỗi khi truy vấn dữ liệu", err);
        return res.status(500).json({ success: false, message: "Lỗi server", error: err.message });
    }
};

const addNewRecipe = async (req, res) => {
    try {
        const user = req.adminUser;
        const body = req.body;

        if (!body.name) {
            return res.status(400).json({ success: false, message: "Tên món ăn là bắt buộc" });
        }

        let imagePath = '';
        let videoPath = '';

        if (req.files && req.files['image']) {
            imagePath = await resolveUploadedMediaPath(req.files['image'][0], {
                folder: 'cooking-recipes/recipes',
                resourceType: 'image'
            });
        } else {
            return res.status(400).json({ success: false, message: "Vui lòng tải lên ảnh đại diện món ăn" });
        }

        if (req.files && req.files['video']) {
            videoPath = await resolveUploadedMediaPath(req.files['video'][0], {
                folder: 'cooking-recipes/videos',
                resourceType: 'video'
            });
        }

        const newRecipeData = {
            name: body.name,
            description: body.description,
            author: user._id,
            image: imagePath,
            video: videoPath,
            servings: body.servings,
            cookTimeMinutes: body.cookTimeMinutes,
            difficulty: body.difficulty || 'Trung bình',
            status: body.status || 'Đã duyệt',

            ingredients: parseJSON(body.ingredients),
            steps: parseJSON(body.steps),
            nutritionAnalysis: parseJSON(body.nutritionAnalysis),

            mealTimeTags: parseJSON(body.mealTimeTags),
            dietTags: parseJSON(body.dietTags),
            regionTags: parseJSON(body.regionTags),
            dishtypeTags: parseJSON(body.dishtypeTags)
        };

        const result = await RecipeService.createRecipe(newRecipeData);

        ActivityLogService.createLog({
            adminId: user._id,
            adminName: user.username,
            adminRole: user.role.roleName,
            adminEmail: user.email,
            action: "CREATE",
            targetCollection: 'Recipe',
            targetId: result._id,
            targetName: result.name,
            description: `${user.role.roleName} ${user.username} đã tạo món ăn: ${result.name}`,
            req: req
        });

        if (result.status === 'Chờ duyệt') {
            await NotificationService.createNotification({
                type: 'RECIPE_NEW',
                message: `${user.username} vừa tạo bài "${result.name}" đang chờ duyệt.`,
                referenceId: result._id,
                referenceModel: 'Recipe'
            });
        }

        return res.status(201).json({ success: true, message: "Thêm món ăn thành công", recipe: result });
    } catch (err) {
        console.error("Lỗi khi thêm món ăn", err);
        return res.status(500).json({ success: false, message: "Có lỗi xảy ra", error: err.message });
    }
};

const updateRecipe = async (req, res) => {
    try {
        const user = req.adminUser;
        const recipeId = req.params.id;
        const body = req.body;

        const existingRecipe = await RecipeService.selectById(recipeId);
        if (!existingRecipe) {
            return res.status(404).json({ success: false, message: "Món ăn không tồn tại" });
        }

        const updateData = { ...body };

        if (body.ingredients) updateData.ingredients = parseJSON(body.ingredients);
        if (body.steps) updateData.steps = parseJSON(body.steps);
        if (body.nutritionAnalysis) updateData.nutritionAnalysis = parseJSON(body.nutritionAnalysis);

        if (body.mealTimeTags) updateData.mealTimeTags = parseJSON(body.mealTimeTags);
        if (body.dietTags) updateData.dietTags = parseJSON(body.dietTags);
        if (body.regionTags) updateData.regionTags = parseJSON(body.regionTags);
        if (body.dishtypeTags) updateData.dishtypeTags = parseJSON(body.dishtypeTags);

        if (updateData.status === 'Đã duyệt') {
            updateData.rejectionReason = '';
        }

        if (req.files) {
            if (req.files['image']) {
                updateData.image = await resolveUploadedMediaPath(req.files['image'][0], {
                    folder: 'cooking-recipes/recipes',
                    resourceType: 'image'
                });
            }
            if (req.files['video']) {
                updateData.video = await resolveUploadedMediaPath(req.files['video'][0], {
                    folder: 'cooking-recipes/videos',
                    resourceType: 'video'
                });
            }
        }

        const updatedRecipe = await RecipeService.updateRecipeById(recipeId, updateData);

        if (updateData.image && existingRecipe.image && existingRecipe.image !== updateData.image) {
            await deleteMediaAsset(existingRecipe.image);
        }
        if (updateData.video && existingRecipe.video && existingRecipe.video !== updateData.video) {
            await deleteMediaAsset(existingRecipe.video);
        }

        // Nếu Admin thay đổi trạng thái duyệt qua form Edit -> bắn thông báo cho User
        if (
            updateData.status &&
            updateData.status !== existingRecipe.status &&
            (updateData.status === 'Đã duyệt' || updateData.status === 'Từ chối')
        ) {
            await notifyRecipeAuthor({
                authorId: existingRecipe.author,
                recipeId: updatedRecipe._id,
                recipeName: updatedRecipe.name,
                status: updateData.status,
                reason: updateData.rejectionReason
            });
        }

        ActivityLogService.createLog({
            adminId: user._id,
            adminName: user.username,
            adminRole: user.role.roleName,
            adminEmail: user.email,
            action: "UPDATE",
            targetCollection: 'Recipe',
            targetId: updatedRecipe._id,
            targetName: updatedRecipe.name,
            description: `${user.role.roleName} ${user.username} đã cập nhật món ăn: ${updatedRecipe.name}`,
            req: req
        });

        return res.status(200).json({ success: true, message: "Cập nhật thành công", recipe: updatedRecipe });
    } catch (err) {
        console.error("Lỗi khi cập nhật", err);
        return res.status(500).json({ success: false, message: "Có lỗi xảy ra", error: err.message });
    }
};

// Duyệt hoặc Từ chối nhanh công thức (gửi kèm Notification cho tác giả)
const moderateRecipe = async (req, res) => {
    try {
        const user = req.adminUser;
        const recipeId = req.params.id;
        const status = normalizeRecipeStatus(req.body.status);
        const { reason } = req.body;

        if (!status || !VALID_STATUSES.includes(status)) {
            return res.status(400).json({
                success: false,
                message: "Trạng thái không hợp lệ. Chỉ chấp nhận: Chờ duyệt (Pending), Đã duyệt (Approved), Từ chối (Rejected)."
            });
        }

        const cleanReason = typeof reason === 'string' ? reason.trim() : '';
        if (status === 'Từ chối' && !cleanReason) {
            return res.status(400).json({
                success: false,
                message: "Vui lòng nhập lý do từ chối để thông báo cho người dùng."
            });
        }

        const existingRecipe = await RecipeService.selectById(recipeId);
        if (!existingRecipe) {
            return res.status(404).json({ success: false, message: "Món ăn không tồn tại" });
        }

        const updatedRecipe = await RecipeService.updateRecipeById(recipeId, {
            status,
            rejectionReason: status === 'Từ chối' ? cleanReason : ''
        });

        await notifyRecipeAuthor({
            authorId: existingRecipe.author,
            recipeId: updatedRecipe._id,
            recipeName: updatedRecipe.name,
            status,
            reason: cleanReason
        });

        ActivityLogService.createLog({
            adminId: user._id,
            adminName: user.username,
            adminRole: user.role.roleName,
            adminEmail: user.email,
            action: "UPDATE",
            targetCollection: 'Recipe',
            targetId: updatedRecipe._id,
            targetName: updatedRecipe.name,
            description: `${user.role.roleName} ${user.username} đã chuyển trạng thái món "${updatedRecipe.name}" sang "${status}"${cleanReason ? ` (Lý do: ${cleanReason})` : ''}`,
            req: req
        });

        return res.status(200).json({
            success: true,
            message: status === 'Đã duyệt' ? "Đã duyệt công thức thành công" : `Đã cập nhật trạng thái: ${status}`,
            recipe: updatedRecipe
        });
    } catch (err) {
        console.error("Lỗi khi duyệt món ăn:", err);
        return res.status(500).json({ success: false, message: "Có lỗi xảy ra", error: err.message });
    }
};

const deleteRecipe = async (req, res) => {
    try {
        const user = req.adminUser;
        const recipeId = req.params.id;
        const deletedRecipe = await RecipeService.deleteRecipeById(recipeId);

        if (!deletedRecipe) {
            return res.status(404).json({ success: false, message: "Món ăn không tồn tại" });
        }

        await deleteMediaAsset(deletedRecipe.image);
        await deleteMediaAsset(deletedRecipe.video);

        // Thông báo cho tác giả nếu bài bị xóa bởi quản trị viên
        if (deletedRecipe.author && String(deletedRecipe.author._id || deletedRecipe.author) !== String(user._id)) {
            await notifyRecipeAuthor({
                authorId: deletedRecipe.author,
                recipeId: deletedRecipe._id,
                recipeName: deletedRecipe.name,
                status: 'Đã xóa'
            });
        }

        ActivityLogService.createLog({
            adminId: user._id,
            adminName: user.username,
            adminRole: user.role.roleName,
            adminEmail: user.email,
            action: "DELETE",
            targetCollection: 'Recipe',
            targetId: deletedRecipe._id,
            targetName: deletedRecipe.name,
            description: `${user.role.roleName} ${user.username} đã xoá món ăn: ${deletedRecipe.name}`,
            req: req
        });

        return res.status(200).json({ success: true, message: "Xoá thành công", recipe: deletedRecipe });
    } catch (err) {
        console.error("Lỗi khi xoá", err);
        return res.status(500).json({ success: false, message: "Có lỗi xảy ra", error: err.message });
    }
};

module.exports = { getRecipes, addNewRecipe, updateRecipe, moderateRecipe, deleteRecipe };
