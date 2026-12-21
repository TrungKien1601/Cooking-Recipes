const Users = require('../../models/User');

const AdminService = {
    // Chỉ dùng nội bộ cho Login / Reset Password để so sánh hash mật khẩu
    async selectByEmailWithPassword(email) {
        return await Users.findOne({ email: email.toLowerCase().trim() }).populate('role').exec();
    },

    // Các hàm truy vấn công khai luôn ẩn password
    async selectByEmail(email) {
        return await Users.findOne({ email: email.toLowerCase().trim() }).select('-password').populate('role').exec();
    },

    async selectById(_id) {
        return await Users.findById(_id).select('-password').populate('role').exec();
    },

    //update
    async updatePictureById(_id, image) {
        const update = { image: image };
        const config = { new: true, runValidators: true };
        return await Users.findByIdAndUpdate(_id, update, config).select('-password').populate('role').exec();
    },

    async updatePassByEmail(email, newHashedPassword) {
        const filter = { email: email.toLowerCase().trim() };
        const update = { password: newHashedPassword };
        const config = { new: true, runValidators: true };
        return await Users.findOneAndUpdate(filter, update, config).select('-password').populate('role').exec();
    },

    async updateUserById(_id, user) {
        const config = { new: true, runValidators: true };
        return await Users.findByIdAndUpdate(_id, user, config).select('-password').populate('role').exec();
    },

    async changeRoleById(_id, newRole) {
        const update = { role: newRole };
        const config = { new: true, runValidators: true };
        return await Users.findByIdAndUpdate(_id, update, config).select('-password').exec();
    },

    async toggleBlockById(_id, isBlocked, blockedReason = '') {
        const update = {
            isBlocked: Boolean(isBlocked),
            blockedReason: isBlocked ? (blockedReason || '') : ''
        };
        const config = { new: true, runValidators: true };
        return await Users.findByIdAndUpdate(_id, update, config).select('-password').exec();
    },

    async changePlanById(_id, plan, resetQuota = false) {
        const update = {
            plan: plan === 'pro' ? 'pro' : 'free',
            planExpiresAt: null,
        };
        if (resetQuota) {
            update.aiUsageCount = 0;
        }
        const config = { new: true, runValidators: true };
        return await Users.findByIdAndUpdate(_id, update, config).select('-password').exec();
    },

    //delete
    async deleteUserById(_id) {
        return await Users.findByIdAndDelete(_id).select('-password').exec();
    }
};

module.exports = AdminService;
