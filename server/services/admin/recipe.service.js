const Recipe = require('../../models/Recipe');

const escapeRegExp = (str) => str.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');

const RecipeService = {
    // Lấy danh sách (Hỗ trợ cả Server-side Pagination lẫn lấy toàn bộ để tương thích ngược)
    async selectAll(options = {}) {
        const { page, limit, search = '', status = [], source = 'ALL' } = options;

        const query = {};
        if (search && search.trim()) {
            query.name = new RegExp(escapeRegExp(search.trim()), 'i');
        }
        if (Array.isArray(status) && status.length > 0) {
            query.status = { $in: status };
        }
        if (source && source !== 'ALL') {
            if (source === 'User') {
                query.$or = [{ source: 'User' }, { source: { $exists: false } }];
            } else {
                query.source = source;
            }
        }

        if (!page) {
            return await Recipe.find(query)
                .populate('author', 'username email role')
                .populate('mealTimeTags dietTags regionTags dishtypeTags', 'name type')
                .sort({ updatedAt: -1 })
                .exec();
        }

        const pageNum = Math.max(parseInt(page, 10) || 1, 1);
        const limitNum = Math.min(Math.max(parseInt(limit, 10) || 10, 1), 100);
        const skip = (pageNum - 1) * limitNum;

        const [items, total] = await Promise.all([
            Recipe.find(query)
                .populate('author', 'username email role')
                .populate('mealTimeTags dietTags regionTags dishtypeTags', 'name type')
                .sort({ updatedAt: -1 })
                .skip(skip)
                .limit(limitNum)
                .lean()
                .exec(),
            Recipe.countDocuments(query)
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

    async selectById(_id) {
        return await Recipe.findById(_id)
            .populate('author', 'username email')
            .populate('ingredients.masterIngredient', 'name')
            .populate('mealTimeTags dietTags regionTags dishtypeTags')
            .exec();
    },

    async createRecipe(recipe) {
        const newRecipe = await Recipe.create(recipe);
        return await newRecipe.populate('author mealTimeTags dietTags regionTags dishtypeTags');
    },

    async updateRecipeById(_id, recipe) {
        const config = { new: true, runValidators: true };
        return await Recipe.findByIdAndUpdate(_id, recipe, config)
            .populate('author mealTimeTags dietTags regionTags dishtypeTags')
            .exec();
    },

    async deleteRecipeById(_id) {
        return await Recipe.findByIdAndDelete(_id)
            .populate('author')
            .exec();
    }
};

module.exports = RecipeService;
