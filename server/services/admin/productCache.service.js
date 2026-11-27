const ProductCache = require('../../models/ProductCache');

const escapeRegExp = (str) => str.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');

const ProductCacheService = {
    async selectPaginated({ page = 1, limit = 15, search = '', source = 'ALL' }) {
        const pageNum = Math.max(parseInt(page, 10) || 1, 1);
        const limitNum = Math.min(Math.max(parseInt(limit, 10) || 15, 1), 100);
        const skip = (pageNum - 1) * limitNum;

        const query = {};
        if (search && search.trim()) {
            const regex = new RegExp(escapeRegExp(search.trim()), 'i');
            query.$or = [
                { barcode: regex },
                { name: regex },
                { category: regex }
            ];
        }
        if (source && source !== 'ALL') {
            query.source = source;
        }

        const [items, total] = await Promise.all([
            ProductCache.find(query)
                .sort({ updatedAt: -1 })
                .skip(skip)
                .limit(limitNum)
                .lean()
                .exec(),
            ProductCache.countDocuments(query)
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

    async createProduct(data) {
        const created = await ProductCache.create(data);
        return created;
    },

    async updateProductById(_id, data) {
        return await ProductCache.findByIdAndUpdate(_id, data, {
            new: true,
            runValidators: true
        }).exec();
    },

    async deleteProductById(_id) {
        return await ProductCache.findByIdAndDelete(_id).exec();
    }
};

module.exports = ProductCacheService;
