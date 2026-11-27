const mongoose = require('mongoose');

const OtpSchema = new mongoose.Schema({
    email: {
        type: String,
        required: true,
        lowercase: true,
        trim: true,
    },
    otp: {
        type: String,
        default: null,
    },
    resetToken: {
        type: String,
        default: null,
    },
    createdAt: {
        type: Date,
        default: Date.now,
        expires: 300, // Tự động xóa sau 5 phút
    }
});

module.exports = mongoose.model('Otp', OtpSchema);
