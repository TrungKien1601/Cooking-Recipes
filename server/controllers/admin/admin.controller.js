const crypto = require('crypto');
const OtpService = require('../../services/admin/otp.service');
const AdminService = require('../../services/admin/admin.service');
const ActivityLogService = require('../../services/admin/actlog.service');

const JwtUtil = require('../../utils/JwtUtils');
const BcryptUtil = require('../../utils/BcryptUtils');
const EmailUtil = require('../../config/mail');
const { resolveUploadedMediaPath, deleteMediaAsset } = require('../../config/cloudinary');

// Đăng nhập
const sigin = async (req, res) => {
    const email = req.body.email?.trim();
    const password = req.body.password;
    if (!email || !password) {
        return res.json({
            success: false,
            message: 'Vui lòng nhập đầy đủ email và mật khẩu.'
        });
    }

    try {
        const user = await AdminService.selectByEmailWithPassword(email);
        if (!user || !await BcryptUtil.compare(password, user.password)) {
            return res.json({ success: false, message: 'Xác thực thất bại. Email hoặc mật khẩu không hợp lệ.' });
        }

        const roleId = typeof user.role === 'object' ? user.role._id : user.role;
        if (roleId !== 1 && roleId !== 2) {
            return res.json({ success: false, message: 'Xác thực thất bại. Chỉ Admin hoặc Moderator mới được đăng nhập.' });
        }

        if (user.isBlocked) {
            return res.json({
                success: false,
                message: `Tài khoản của bạn đã bị khóa.${user.blockedReason ? ' Lý do: ' + user.blockedReason : ''}`
            });
        }

        const token = JwtUtil.genToken(user);
        const safeUser = user.toObject();
        delete safeUser.password;

        ActivityLogService.createLog({
            adminId: user._id,
            adminName: user.username,
            adminRole: user.role.roleName,
            adminEmail: user.email,
            action: "LOGIN",
            targetCollection: 'User',
            targetId: user._id,
            targetName: user.username,
            description: `${user.role.roleName} ${user.username} đã đăng nhập`,
            req: req
        });

        return res.json({
            success: true,
            message: 'Authentication successful',
            user: safeUser,
            token: token,
        });
    } catch (error) {
        return res.status(500).json({
            success: false,
            message: 'Internal server error',
            error: error.message
        });
    }
};

const checkToken = async (req, res) => {
    const token = req.headers['x-access-token'] || req.headers['authorization'];
    res.json({
        success: true,
        message: 'Token is valid',
        token: token
    });
};

// Quên mật khẩu - Gửi OTP (Chỉ dành cho Admin / Moderator, KHÔNG trả OTP về response)
const sentOtp = async (req, res) => {
    const email = req.body.email?.trim();
    if (!email) {
        return res.status(400).json({ success: false, message: "Vui lòng nhập email" });
    }

    try {
        const user = await AdminService.selectByEmail(email);
        const roleId = typeof user?.role === 'object' ? user.role._id : user?.role;
        if (!user || (roleId !== 1 && roleId !== 2)) {
            return res.status(404).json({
                success: false,
                message: "Không tìm thấy tài khoản hoặc tài khoản không có quyền truy cập quản trị"
            });
        }

        const otpCode = crypto.randomInt(100000, 1000000).toString();
        await OtpService.createOtp(email, otpCode);
        const sendResult = await EmailUtil.send(email, otpCode);

        if (sendResult) {
            return res.json({ success: true, message: "Mã OTP đã được gửi đến email của bạn" });
        } else {
            return res.status(500).json({ success: false, message: "Lỗi khi gửi email xác nhận" });
        }
    } catch (err) {
        console.error(err);
        return res.status(500).json({ success: false, message: "Lỗi server", error: err.message });
    }
};

// Xác thực OTP -> Cấp resetToken một lần
const verifyOtp = async (req, res) => {
    const email = req.body.email?.trim();
    const otp = req.body.otp?.toString().trim();

    if (!otp || !email) {
        return res.status(400).json({ success: false, message: "Vui lòng nhập đầy đủ thông tin." });
    }

    try {
        const validOtp = await OtpService.findOtpByEmail(email, otp);
        if (!validOtp) {
            return res.json({ success: false, message: "Mã OTP không đúng hoặc đã hết hạn." });
        }

        const resetToken = crypto.randomBytes(32).toString('hex');
        await OtpService.markOtpVerifiedAndIssueToken(email, resetToken);

        return res.json({
            success: true,
            message: "Xác thực OTP thành công.",
            resetToken
        });
    } catch (err) {
        console.error(err);
        return res.status(500).json({ success: false, message: "Lỗi server", error: err.message });
    }
};

// Đặt lại mật khẩu - Bắt buộc phải có resetToken hợp lệ từ bước verifyOtp
const resetPassword = async (req, res) => {
    const email = req.body.email?.trim();
    const newPassword = req.body.password;
    const resetToken = req.body.resetToken;

    if (!email || !newPassword || !resetToken) {
        return res.status(400).json({
            success: false,
            message: "Thiếu thông tin hoặc phiên xác thực OTP không hợp lệ."
        });
    }

    if (newPassword.length < 6) {
        return res.status(400).json({
            success: false,
            message: "Mật khẩu mới phải có ít nhất 6 ký tự."
        });
    }

    try {
        const validSession = await OtpService.verifyResetToken(email, resetToken);
        if (!validSession) {
            return res.status(403).json({
                success: false,
                message: "Phiên đặt lại mật khẩu không hợp lệ hoặc đã hết hạn. Vui lòng xác thực lại OTP."
            });
        }

        const admin = await AdminService.selectByEmailWithPassword(email);
        const roleId = typeof admin?.role === 'object' ? admin.role._id : admin?.role;
        if (!admin || (roleId !== 1 && roleId !== 2)) {
            return res.status(404).json({ success: false, message: "Tài khoản quản trị không tồn tại." });
        }

        const isSamePassword = await BcryptUtil.compare(newPassword, admin.password);
        if (isSamePassword) {
            return res.json({ success: false, message: "Mật khẩu mới không được trùng với mật khẩu cũ." });
        }

        const newHashedPassword = await BcryptUtil.hash(newPassword);
        await AdminService.updatePassByEmail(email, newHashedPassword);
        await OtpService.deleteOtpByEmail(email);

        return res.json({ success: true, message: "Mật khẩu đã được cập nhật." });
    } catch (err) {
        console.error(err);
        return res.status(500).json({ success: false, message: "Lỗi server", error: err.message });
    }
};

// User-Function (Đã được requireStaff kiểm tra trước đó)
const authMe = async (req, res) => {
    try {
        const user = req.adminUser || await AdminService.selectById(req.decoded._id);
        if (!user) {
            return res.status(401).json({ success: false, message: "Tài khoản không tồn tại." });
        }
        return res.json({ success: true, user });
    } catch (err) {
        return res.status(500).json({ success: false, message: err.message });
    }
};

const updateUser = async (req, res) => {
    const _id = req.decoded._id;
    const username = req.body.username?.trim();
    const phone = req.body.phone?.trim();
    if (!username || !phone) {
        return res.status(400).json({ success: false, message: "Họ tên và số điện thoại không được để trống." });
    }

    try {
        const user = await AdminService.updateUserById(_id, { username, phone });
        if (!user) {
            return res.status(404).json({ success: false, message: "Không tìm thấy tài khoản." });
        }

        ActivityLogService.createLog({
            adminId: user._id,
            adminName: user.username,
            adminRole: user.role.roleName,
            adminEmail: user.email,
            action: "UPDATE",
            targetCollection: 'User',
            targetId: user._id,
            targetName: user.username,
            description: `${user.role.roleName} ${user.username} đã thay đổi thông tin cá nhân`,
            req: req
        });
        return res.json({ success: true, message: "Cập nhật thành công", user });
    } catch (err) {
        return res.status(500).json({ success: false, message: err.message });
    }
};

// Xử lý hình ảnh đại diện
const uploadAvatar = async (req, res) => {
    try {
        const _id = req.decoded._id;
        const currentUser = req.adminUser || await AdminService.selectById(_id);
        if (!currentUser) {
            return res.status(404).json({ success: false, message: "Không tìm thấy tài khoản" });
        }

        if (!req.file) {
            return res.status(400).json({ success: false, message: 'Chưa chọn file ảnh' });
        }

        const oldImagePath = currentUser.image;
        const webPath = await resolveUploadedMediaPath(req.file, {
            folder: 'cooking-recipes/avatars',
            resourceType: 'image'
        });
        const updatedUser = await AdminService.updatePictureById(_id, webPath);

        if (!updatedUser) {
            await deleteMediaAsset(webPath);
            return res.status(404).json({ success: false, message: "Không tìm thấy tài khoản" });
        }

        // Dọn dẹp ảnh đại diện cũ trên đĩa hoặc Cloudinary (nếu không phải ảnh mặc định)
        if (oldImagePath && oldImagePath !== webPath) {
            await deleteMediaAsset(oldImagePath);
        }

        return res.json({
            success: true,
            message: 'Upload thành công',
            user: updatedUser,
            filePath: webPath,
        });
    } catch (err) {
        console.error("Lỗi khi upload hình ảnh:", err);
        return res.status(500).json({ success: false, message: "Lỗi khi tải ảnh lên", error: err.message });
    }
};

module.exports = { sigin, checkToken, sentOtp, verifyOtp, resetPassword, authMe, updateUser, uploadAvatar };
