const Notification = require('../../models/BackEndNotification');

const NotificationService = {
    // 1. Lấy danh sách thông báo
    async getNotifications(limit = 20) {
        return await Notification.find()
            .sort({ createdAt: -1 })
            .limit(limit)
            .populate('referenceId', 'name username image')
            .exec();
    },

    // 2. Đếm số thông báo chưa đọc
    async countUnread() {
        return await Notification.countDocuments({ isRead: false });
    },

    // 3. Đánh dấu tất cả là đã đọc
    async markAllAsRead() {
        return await Notification.updateMany({ isRead: false }, { isRead: true });
    },

    // 4. Đánh dấu 1 thông báo đã đọc
    async markOneAsRead(id) {
        return await Notification.findByIdAndUpdate(id, { isRead: true }, { new: true }).exec();
    },

    // 5. Tạo thông báo mới
    async createNotification(data) {
        const noti = new Notification(data);
        return await noti.save();
    }
};

module.exports = NotificationService;
