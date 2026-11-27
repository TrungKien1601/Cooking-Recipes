const NotificationService = require('../../services/admin/notification.service');

const getList = async (req, res) => {
    try {
        const limit = Math.min(Math.max(parseInt(req.query.limit, 10) || 20, 1), 100);
        const list = await NotificationService.getNotifications(limit);
        const unread = await NotificationService.countUnread();
        return res.json({ success: true, notifications: list, unreadCount: unread });
    } catch (err) {
        console.error(err);
        return res.status(500).json({ success: false, message: err.message });
    }
};

const markRead = async (req, res) => {
    try {
        await NotificationService.markAllAsRead();
        return res.json({ success: true });
    } catch (err) {
        return res.status(500).json({ success: false, message: err.message });
    }
};

const markOneRead = async (req, res) => {
    try {
        const updated = await NotificationService.markOneAsRead(req.params.id);
        return res.json({ success: true, notification: updated });
    } catch (err) {
        return res.status(500).json({ success: false, message: err.message });
    }
};

module.exports = { getList, markRead, markOneRead };
