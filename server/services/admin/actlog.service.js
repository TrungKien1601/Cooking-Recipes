const ActivityLog = require('../../models/ActivityLog');

const escapeRegExp = (str) => str.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');

const ActivityLogService = {
    async selectAll(options = {}) {
        const { page, limit, search = '', roles = [], actions = [] } = options;

        const query = {};
        if (search && search.trim()) {
            const regex = new RegExp(escapeRegExp(search.trim()), 'i');
            query.$or = [
                { adminName: regex },
                { targetName: regex },
                { description: regex }
            ];
        }
        if (Array.isArray(roles) && roles.length > 0) {
            query.adminRole = { $in: roles };
        }
        if (Array.isArray(actions) && actions.length > 0) {
            query.action = { $in: actions };
        }

        if (!page) {
            return await ActivityLog.find(query).sort({ createdAt: -1 }).exec();
        }

        const pageNum = Math.max(parseInt(page, 10) || 1, 1);
        const limitNum = Math.min(Math.max(parseInt(limit, 10) || 15, 1), 100);
        const skip = (pageNum - 1) * limitNum;

        const [items, total] = await Promise.all([
            ActivityLog.find(query)
                .sort({ createdAt: -1 })
                .skip(skip)
                .limit(limitNum)
                .lean()
                .exec(),
            ActivityLog.countDocuments(query)
        ]);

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

    async filterLogs(value) {
        const keyword = { action: { $in: value } };
        return await ActivityLog.find(keyword).sort({ createdAt: -1 }).exec();
    },

    async createLog(data) {
        try {
            ActivityLog.create({
                adminId: data.adminId,
                adminName: data.adminName,
                adminRole: data.adminRole,
                adminEmail: data.adminEmail,
                action: data.action,
                targetCollection: data.targetCollection,
                targetId: data.targetId,
                targetName: data.targetName,
                description: data.description,
                ipAddress: data.req ? data.req.ip : null,
                userAgent: data.req ? data.req.headers['user-agent'] : null
            });

            console.log(`[LOG CREATE] ${data.action} - ${data.description}`);
        } catch (err) {
            console.log('Ghi log thất bại:', err);
        }
    }
};

module.exports = ActivityLogService;
