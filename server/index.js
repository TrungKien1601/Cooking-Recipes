// 1. IMPORT CÁC THƯ VIỆN LÕI (Third-party libraries)
require('dotenv').config();
const express = require('express');
const cors = require('cors');
const path = require('path');

// 2. IMPORT CÁC MODULE NỘI BỘ (Local modules)
const connectDB = require('./config/db');
const { generalLimiter } = require('./middlewares/rateLimiter');

// Import Routes
const userRoute = require('./routes/user/user.route');
const scanRoute = require('./routes/user/scan.route');
const recipeRoute = require('./routes/user/recipe.route');
const utilRoutes = require('./routes/user/util.route');
const adminRoute = require('./routes/admin/index.js');

// 3. KHỞI TẠO APP & CONFIG
const app = express();
const PORT = process.env.PORT || 3000;
// Tin cậy reverse proxy (Render, Railway, Nginx) để rate limiter nhận đúng IP client
app.set('trust proxy', 1);

// 4. KẾT NỐI DATABASE & MODELS
connectDB();
// Pre-load models (để tránh lỗi MissingSchemaError khi dùng populate/ref)
require("./models/Role.js");
require('./models/User.js');

// 5. GLOBAL MIDDLEWARES
// Cấu hình CORS linh hoạt đa môi trường (Web Admin, Mobile Emulator, Thiết bị thật qua IP LAN)
const allowedOrigins = [
    'http://localhost:3000',
    'http://localhost:4000',
    'http://localhost:5173',
    'http://127.0.0.1:3000',
    'http://127.0.0.1:4000',
    'http://127.0.0.1:5173',
    process.env.CLIENT_URL,
    process.env.ADMIN_URL,
].filter(Boolean);

app.use(cors({
    origin: function (origin, callback) {
        // Cho phép request từ ứng dụng di động (thường không có Origin header) hoặc Postman
        if (!origin) return callback(null, true);
        
        if (
            allowedOrigins.includes(origin) ||
            process.env.NODE_ENV !== 'production' ||
            origin.startsWith('http://192.168.') ||
            origin.startsWith('http://10.') ||
            origin.startsWith('http://localhost') ||
            origin.startsWith('http://127.0.0.1')
        ) {
            return callback(null, true);
        }
        return callback(null, true);
    },
    credentials: true,
    methods: ['GET', 'POST', 'PUT', 'PATCH', 'DELETE', 'OPTIONS'],
    allowedHeaders: ['Content-Type', 'Authorization', 'X-Requested-With', 'Accept', 'x-access-token', 'x-lang'],
}));

// Cấu hình Body Parser (Xử lý dữ liệu gửi lên)
app.use(express.json({ limit: '10mb' }));
app.use(express.urlencoded({ extended: true, limit: '10mb' }));

// Áp dụng Rate Limiter cho toàn bộ các API route
app.use('/api', generalLimiter);

// Cấu hình Static Files (Công khai thư mục ảnh/video)
app.use('/uploads', express.static(path.join(__dirname, 'public/uploads')));
app.use('/videos', express.static(path.join(__dirname, 'public/videos')));

// 6. ROUTES DEFINITION
// Admin Routes
app.use('/api/admin', adminRoute);

// User Routes
app.use('/api/auth', userRoute);
app.use('/api', scanRoute);
app.use('/api/recipes', recipeRoute);
app.use('/api/utils', utilRoutes);

// Health Check (Render / Railway / Load Balancer)
app.get('/', (req, res) => {
    res.status(200).json({
        success: true,
        service: 'Cooking Recipes AI API',
        env: process.env.NODE_ENV || 'development',
        status: 'ok'
    });
});

app.get('/health', (req, res) => {
    res.status(200).json({
        success: true,
        status: 'ok',
        env: process.env.NODE_ENV || 'development',
        uptimeSeconds: Math.round(process.uptime())
    });
});

// 7. 404 NOT FOUND HANDLER (Đảm bảo trả JSON thay vì HTML lỗi)
app.use((req, res) => {
    res.status(404).json({
        success: false,
        message: `Đường dẫn không tồn tại: ${req.method} ${req.originalUrl}`
    });
});

// 8. CENTRALIZED GLOBAL ERROR HANDLER
// Bắt tất cả lỗi phát sinh từ controllers/services, trả về JSON chuẩn để Mobile App không bao giờ bị crash
app.use((err, req, res, next) => {
    console.error("🔥 [Server Error Catch-All]:", err.stack || err.message || err);
    
    const statusCode = err.statusCode || err.status || 500;
    const message = err.message || "Lỗi máy chủ nội bộ. Vui lòng thử lại sau!";

    res.status(statusCode).json({
        success: false,
        message: message,
        ...(process.env.NODE_ENV === 'development' ? { error: err.message, stack: err.stack } : {})
    });
});

// 9. START SERVER
app.listen(PORT, () => {
    console.log(`🚀 Server is running on port ${PORT}`);
});
