const UserProfile = require('../../models/UserProfile');
const AdminService = require('../../services/admin/admin.service');

const escapeRegExp = (str) => str.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');

const UserProfileService = {
    async selectAll(options = {}) {
        const { page, limit, search = '', filters = [] } = options;

        // Giữ tương thích ngược nếu không truyền page
        if (!page) {
            const profiles = await UserProfile.find()
                .populate('user', '-password')
                .sort({ updatedAt: -1 })
                .lean()
                .exec();
            return profiles.filter(p => p.user !== null);
        }

        const pageNum = Math.max(parseInt(page, 10) || 1, 1);
        const limitNum = Math.min(Math.max(parseInt(limit, 10) || 15, 1), 100);
        const skip = (pageNum - 1) * limitNum;

        const matchConditions = [];

        if (search && search.trim()) {
            const regex = new RegExp(escapeRegExp(search.trim()), 'i');
            matchConditions.push({
                $or: [
                    { 'user.username': regex },
                    { 'user.email': regex }
                ]
            });
        }

        if (Array.isArray(filters) && filters.length > 0) {
            const hasVerified = filters.includes('verified');
            const hasUnverified = filters.includes('unverified');
            if (hasVerified !== hasUnverified) {
                matchConditions.push({ 'user.isVerified': hasVerified });
            }

            const hasSurveyDone = filters.includes('survey_done');
            const hasSurveyPending = filters.includes('survey_pending');
            if (hasSurveyDone !== hasSurveyPending) {
                matchConditions.push({ 'user.isSurveyDone': hasSurveyDone });
            }

            const hasActive = filters.includes('active');
            const hasBlocked = filters.includes('blocked');
            if (hasActive !== hasBlocked) {
                matchConditions.push({ 'user.isBlocked': hasBlocked ? true : { $ne: true } });
            }

            const hasPro = filters.includes('pro');
            const hasFree = filters.includes('free');
            if (hasPro !== hasFree) {
                matchConditions.push({ 'user.plan': hasPro ? 'pro' : { $ne: 'pro' } });
            }
        }

        const pipeline = [
            {
                $lookup: {
                    from: 'users',
                    localField: 'user',
                    foreignField: '_id',
                    as: 'user'
                }
            },
            { $unwind: '$user' },
            { $project: { 'user.password': 0 } },
        ];

        if (matchConditions.length > 0) {
            pipeline.push({ $match: { $and: matchConditions } });
        }

        pipeline.push(
            { $sort: { updatedAt: -1 } },
            {
                $facet: {
                    totalCount: [{ $count: 'count' }],
                    items: [{ $skip: skip }, { $limit: limitNum }]
                }
            }
        );

        const aggResult = await UserProfile.aggregate(pipeline);
        const facet = aggResult[0] || {};
        const total = facet.totalCount?.[0]?.count || 0;
        const items = facet.items || [];

        return {
            items,
            pagination: {
                total,
                page: pageNum,
                limit: limitNum,
                totalPages: Math.ceil(total / limitNum) || 1
            }
        };
    },

    async selectProfileById(profileId) {
        return await UserProfile.findById(profileId).populate('user', '-password').exec();
    },

    async changeUserRoleById(profileId, newRole) {
        const profile = await this.selectProfileById(profileId);
        if (!profile || !profile.user) return null;
        await AdminService.changeRoleById(profile.user._id, newRole);
        return await UserProfile.findById(profileId).populate('user', '-password').exec();
    },

    async toggleBlockUserById(profileId, isBlocked, blockedReason = '') {
        const profile = await this.selectProfileById(profileId);
        if (!profile || !profile.user) return null;
        await AdminService.toggleBlockById(profile.user._id, isBlocked, blockedReason);
        return await UserProfile.findById(profileId).populate('user', '-password').exec();
    },

    async changeUserPlanById(profileId, plan, resetQuota = false) {
        const profile = await this.selectProfileById(profileId);
        if (!profile || !profile.user) return null;
        await AdminService.changePlanById(profile.user._id, plan, resetQuota);
        return await UserProfile.findById(profileId).populate('user', '-password').exec();
    }
};

module.exports = UserProfileService;
