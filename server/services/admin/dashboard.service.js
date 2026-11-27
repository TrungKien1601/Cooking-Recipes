const Users = require('../../models/User');
const Recipes = require('../../models/Recipe');
const MasterIngredients = require('../../models/MasterIngredients');

const DashboardService = {
    /**
     * Lấy tổng số lượng & các chỉ số tổng hợp cho Dashboard bằng Aggregation (tránh tải toàn bộ bảng Recipe về client)
     */
    async getSystemCounts() {
        const [totalUsers, totalIngredients, recipeFacet, pendingRecipes] = await Promise.all([
            Users.countDocuments({}),
            MasterIngredients.countDocuments({}),
            Recipes.aggregate([
                {
                    $facet: {
                        total: [{ $count: "count" }],
                        byStatus: [
                            { $group: { _id: "$status", count: { $sum: 1 } } }
                        ],
                        byDifficulty: [
                            { $group: { _id: "$difficulty", count: { $sum: 1 } } }
                        ],
                        bySource: [
                            { $group: { _id: "$source", count: { $sum: 1 } } }
                        ]
                    }
                }
            ]),
            Recipes.find({ status: 'Chờ duyệt' })
                .select('name image servings cookTimeMinutes status difficulty source author createdAt')
                .populate('author', 'username email')
                .sort({ createdAt: -1 })
                .limit(5)
                .lean()
                .exec()
        ]);

        const facet = recipeFacet[0] || {};
        const totalRecipes = facet.total?.[0]?.count || 0;

        const mapCounts = (arr) => {
            const out = {};
            (arr || []).forEach(item => {
                if (item._id) out[item._id] = item.count;
            });
            return out;
        };

        const statusMap = mapCounts(facet.byStatus);
        const diffMap = mapCounts(facet.byDifficulty);
        const sourceMap = mapCounts(facet.bySource);

        return {
            users: totalUsers,
            recipes: totalRecipes,
            ingredients: totalIngredients,
            pendingRecipesCount: statusMap['Chờ duyệt'] || 0,
            statusBreakdown: {
                pending: statusMap['Chờ duyệt'] || 0,
                approved: statusMap['Đã duyệt'] || 0,
                rejected: statusMap['Từ chối'] || 0,
            },
            difficultyBreakdown: {
                easy: diffMap['Dễ'] || 0,
                medium: diffMap['Trung bình'] || 0,
                hard: diffMap['Khó'] || 0,
            },
            sourceBreakdown: {
                user: sourceMap['User'] || 0,
                ai: sourceMap['AI'] || 0,
            },
            pendingRecipes: pendingRecipes || []
        };
    },

    // Lấy dữ liệu biểu đồ tăng trưởng theo tháng trong năm hiện tại
    async getGrowthChartData() {
        const currentYear = new Date().getFullYear();

        const createPipeline = () => [
            {
                $match: {
                    createdAt: {
                        $gte: new Date(`${currentYear}-01-01`),
                        $lte: new Date(`${currentYear}-12-31T23:59:59.999Z`)
                    }
                }
            },
            {
                $group: {
                    _id: { $month: "$createdAt" },
                    count: { $sum: 1 }
                }
            },
            { $sort: { _id: 1 } }
        ];

        const [userStats, recipeStats] = await Promise.all([
            Users.aggregate(createPipeline()),
            Recipes.aggregate(createPipeline())
        ]);

        const formatData = (data) => {
            const result = Array(12).fill(0);
            data.forEach(item => {
                if (item._id >= 1 && item._id <= 12) {
                    result[item._id - 1] = item.count;
                }
            });
            return result;
        };

        return {
            users: formatData(userStats),
            recipes: formatData(recipeStats)
        };
    }
};

module.exports = DashboardService;
