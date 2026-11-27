const mongoose = require('mongoose');

const connectDB = async () => {
    // Hỗ trợ cả MONGODB_URI trực tiếp hoặc ghép từ 4 biến rời (DB_USER, DB_PASS, DB_SERVER, DB_DATABASE)
    const uri = process.env.MONGODB_URI || 
        ('mongodb+srv://' + process.env.DB_USER + ':' + process.env.DB_PASS + '@' + process.env.DB_SERVER + '/' + process.env.DB_DATABASE);

    mongoose.connect(uri).then(() => {
        console.log('✅ MongoDB Connected successfully!');
    }).catch((err) => {
        console.error('❌ MongoDB Connection Error:', err.message);
    });
};

module.exports = connectDB;
