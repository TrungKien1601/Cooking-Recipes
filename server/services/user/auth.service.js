const { OAuth2Client } = require('google-auth-library');
const mongoose = require('mongoose');
const User = require('../../models/User');
const Otp = require('../../models/Otp');
const UserProfile = require('../../models/UserProfile');
const Recipe = require('../../models/Recipe');
const PantryItem = require('../../models/PantryItem');
const RecipeHistory = require('../../models/RecipeHistory');
const Collection = require('../../models/Collection');
const Notification = require('../../models/Notification');
const EmailUtil = require('../../config/mail');
const bcrypt = require('../../utils/BcryptUtils');
const jwt = require('../../utils/JwtUtils');
const NotificationService = require('../admin/notification.service');
const { deleteMediaAsset } = require('../../config/cloudinary');
const { getAiQuotaForUser, buildQuotaSnapshot } = require('./quota.service');

const GOOGLE_CLIENT_ID = process.env.GOOGLE_CLIENT_ID;
const client = new OAuth2Client(GOOGLE_CLIENT_ID);

const prepareUserForToken = (user) => {
    const userObj = user.toObject ? user.toObject() : user;
    // Tốt nhất nên xử lý default role trong Model, đây chỉ là fallback
    if (!userObj.role) {
        userObj.role = { _id: "user_role_id", roleName: "User" };
    }
    return userObj;
};

const AuthService = {
    async processGoogleLogin(idToken) {
        try {
            const ticket = await client.verifyIdToken({
                idToken: idToken,
                audience: [process.env.GOOGLE_CLIENT_ID, process.env.GOOGLE_CLIENT_ID_ANDROID],
            });
            const { email, name, picture, sub } = ticket.getPayload();
            
            let user = await User.findOne({ email });

            if (user) {
                if (user.isBlocked) {
                    throw new Error(`Tài khoản của bạn đã bị khóa.${user.blockedReason ? ' Lý do: ' + user.blockedReason : ''}`);
                }
                // Update nhẹ nhàng chỉ khi cần thiết
                let hasChange = false;
                if (!user.googleid) { user.googleid = sub; hasChange = true; }
                if (picture && (!user.image || !user.image.startsWith('http'))) { 
                    user.image = picture; hasChange = true; 
                }
                if (hasChange) await user.save();
            } else {
                // Dùng Transaction để đảm bảo tạo cả User và Profile
                const session = await mongoose.startSession();
                session.startTransaction();
                try {
                    user = await User.create([{
                        email, 
                        username: name, 
                        image: picture, 
                        googleid: sub, 
                        isSurveyDone: false, 
                        isVerified: true
                        // Nên thêm default role ở đây
                    }], { session });
                    
                    user = user[0]; // create với session trả về array
                    await UserProfile.create([{ user: user._id }], { session });

                    await session.commitTransaction();
                    NotificationService.createNotification({
                        type: 'USER_NEW',
                        message: `Người dùng mới "${user.username}" vừa đăng ký bằng Google.`,
                        referenceId: user._id,
                        referenceModel: 'User'
                    }).catch(err => console.warn('Noti error:', err.message));
                } catch (err) {
                    await session.abortTransaction();
                    throw err;
                } finally {
                    session.endSession();
                }
            }

            return {
                token: jwt.genToken(prepareUserForToken(user)),
                userId: user._id,
                isSurveyDone: user.isSurveyDone,
                userData: {
                    email: user.email,
                    name: user.username,
                    image: user.image,
                    plan: user.plan || 'free',
                    aiQuota: buildQuotaSnapshot(user)
                }
            };
        } catch (error) {
            console.error("Google Login Error:", error);
            if (error.message && error.message.includes("bị khóa")) {
                throw error;
            }
            throw new Error("Google Login thất bại.");
        }
    },

    async processLogin(email, password) {
        const user = await User.findOne({ email });
        if (!user || !user.password) throw new Error("Email hoặc mật khẩu không đúng.");
        if (user.isBlocked) {
            throw new Error(`Tài khoản của bạn đã bị khóa.${user.blockedReason ? ' Lý do: ' + user.blockedReason : ''}`);
        }
        
        const isMatch = await bcrypt.compare(password, user.password);
        if (!isMatch) throw new Error("Email hoặc mật khẩu không đúng.");

        const [token, userProfile] = await Promise.all([
            Promise.resolve(jwt.genToken(prepareUserForToken(user))),
            UserProfile.findOne({ user: user._id }).lean()
        ]);

        const fullData = {
            ...user.toObject(),
            ...(userProfile || {}),
            aiQuota: buildQuotaSnapshot(user)
        };
        delete fullData.password;

        return { token, userId: user._id, isSurveyDone: user.isSurveyDone, data: fullData };
    },

    async sendOtpCode(email, type, lang) {
        const user = await User.findOne({ email });
        if (type === 'register' && user) throw new Error("Tài khoản đã tồn tại!");
        if (type === 'forgot' && !user) throw new Error("Tài khoản chưa đăng ký.");

        const otpCode = Math.floor(100000 + Math.random() * 900000).toString();
        await Otp.findOneAndUpdate(
            { email },
            { otp: otpCode, createdAt: new Date() }, // Cập nhật thời gian để check TTL
            { upsert: true, new: true, setDefaultsOnInsert: true }
        );
        const sent = await EmailUtil.send(email, otpCode, lang);
        if (!sent) {
            throw new Error(
                lang === 'en'
                    ? 'Failed to send OTP email. Please try again later.'
                    : 'Không thể gửi email OTP lúc này. Vui lòng thử lại sau.'
            );
        }
        return {
            success: true,
            message: lang === 'en' ? "OTP has been sent to your email" : "Đã gửi OTP qua Email"
        };
    },

    async verifyAndRegisterUser(data) {
        const { email, password, username, otp, phone } = data;
        
        // Check OTP trước để đỡ query User nếu OTP sai
        const validOtp = await Otp.findOne({ email, otp });
        if (!validOtp) throw new Error("OTP sai hoặc hết hạn!");
        
        const emailExists = await User.exists({ email });
        if (emailExists) throw new Error("Email đã được sử dụng!");

        const hashedPassword = await bcrypt.hash(password);

        // Transaction
        const session = await mongoose.startSession();
        session.startTransaction();
        let newUser;
        try {
            const users = await User.create([{
                username, email, phone,
                password: hashedPassword,
                isVerified: true,
                isSurveyDone: false
            }], { session });
            newUser = users[0];

            await UserProfile.create([{ user: newUser._id }], { session });
            await Otp.deleteOne({ email }).session(session);

            await session.commitTransaction();
            NotificationService.createNotification({
                type: 'USER_NEW',
                message: `Thành viên mới "${newUser.username}" vừa đăng ký tài khoản.`,
                referenceId: newUser._id,
                referenceModel: 'User'
            }).catch(err => console.warn('Noti error:', err.message));
        } catch (err) {
            await session.abortTransaction();
            throw err;
        } finally {
            session.endSession();
        }

        const token = jwt.genToken(prepareUserForToken(newUser));
        const { password: _, ...userData } = newUser.toObject();

        return { token, userData, userId: newUser._id };
    },

    async processPasswordReset(email, otp, newPassword) {
        if (!newPassword || String(newPassword).length < 6) {
            throw new Error("Mật khẩu mới phải có ít nhất 6 ký tự.");
        }

        const validOtp = await Otp.findOne({ email, otp });
        if (!validOtp) throw new Error("OTP sai hoặc hết hạn!");

        const user = await User.findOne({ email });
        if (!user) throw new Error("Tài khoản chưa đăng ký.");
        if (user.isBlocked) {
            throw new Error(`Tài khoản của bạn đã bị khóa.${user.blockedReason ? ' Lý do: ' + user.blockedReason : ''}`);
        }

        user.password = await bcrypt.hash(newPassword);
        await user.save();
        await Otp.deleteOne({ email });

        return { token: jwt.genToken(prepareUserForToken(user)) };
    },

    async getUserProfile(identifier, req) {
        const query = mongoose.Types.ObjectId.isValid(identifier) 
            ? { _id: identifier } 
            : { email: identifier };
            
        const user = await User.findOne(query).select('-password');
        if (!user) throw new Error("Không tìm thấy User");
        const profile = await UserProfile.findOne({ user: user._id }).lean();
        let finalImage = user.image;

        if (user.image && !user.image.match(/^https?:\/\//)) {
            finalImage = `${req.protocol}://${req.get('host')}/${user.image}`;
        }
        return {
            ...user.toObject(),
            ...(profile || {}),
            _id: user._id,
            image: finalImage,
            aiQuota: buildQuotaSnapshot(user)
        };
    },
    async updateUserProfile(userId, updateFields) {
        let { username, image, height, weight, ...otherData } = updateFields;
        const userUpdate = {};
        if (username) userUpdate.username = username;
        if (image) userUpdate.image = image;

        if (Object.keys(userUpdate).length > 0) {
            await User.findByIdAndUpdate(userId, userUpdate);
        }
        
        const profileUpdateData = { ...otherData };
        if (height !== undefined) profileUpdateData.height = (typeof height === 'number') ? { value: height, unit: 'cm' } : height;
        if (weight !== undefined) profileUpdateData.weight = (typeof weight === 'number') ? { value: weight, unit: 'kg' } : weight;

        return await UserProfile.findOneAndUpdate(
            { user: userId }, profileUpdateData, { new: true, upsert: true }
        );
    },
    
    async getMealPlanData(identifier) {
        let userIdToSearch = identifier;
        if (!mongoose.Types.ObjectId.isValid(identifier)) {
            const userObj = await User.findOne({ email: identifier }).select('_id'); // Chỉ lấy _id cho nhẹ
            if (!userObj) throw new Error("User không tồn tại");
            userIdToSearch = userObj._id;
        }
        const profile = await UserProfile.findOne({ user: userIdToSearch }).lean();
        if (!profile) throw new Error("Chưa có hồ sơ sức khỏe");
        
        return {
            nutrition: profile.nutritionTargets,
            meals: profile.ai_meal_suggestions || [],
            recommendations: profile.ai_recommendations || []
        };
    },
    
    async updateAvatar(userId, imagePath) {
        const existingUser = await User.findById(userId).select('image');
        const updatedUser = await User.findByIdAndUpdate(userId, { image: imagePath }, { new: true });

        if (updatedUser && existingUser?.image && existingUser.image !== imagePath) {
            await deleteMediaAsset(existingUser.image);
        }
        return updatedUser;
    },

    /**
     * Xóa vĩnh viễn tài khoản người dùng & toàn bộ dữ liệu liên quan (tuân thủ App Store / Google Play)
     */
    async deleteMyAccount(userId, { password, confirmText } = {}, lang = 'vi') {
        const isEn = lang === 'en';
        const user = await User.findById(userId);
        if (!user) {
            throw new Error(isEn ? 'Account not found.' : 'Không tìm thấy tài khoản.');
        }

        const roleId = typeof user.role === 'object' ? user.role._id : user.role;
        if (roleId === 1 || roleId === 2) {
            throw new Error(
                isEn
                    ? 'Staff accounts cannot be deleted from the mobile app.'
                    : 'Tài khoản quản trị không thể tự xóa từ ứng dụng di động.'
            );
        }

        const normalizedConfirm = typeof confirmText === 'string' ? confirmText.trim().toUpperCase() : '';
        if (user.password && !user.googleid) {
            if (!password || typeof password !== 'string') {
                throw new Error(isEn ? 'Please enter your password to confirm deletion.' : 'Vui lòng nhập mật khẩu để xác nhận xóa tài khoản.');
            }
            const isMatch = await bcrypt.compare(password, user.password);
            if (!isMatch) {
                throw new Error(isEn ? 'Incorrect password.' : 'Mật khẩu xác nhận không đúng.');
            }
        } else if (password && user.password) {
            const isMatch = await bcrypt.compare(password, user.password);
            if (!isMatch) {
                throw new Error(isEn ? 'Incorrect password.' : 'Mật khẩu xác nhận không đúng.');
            }
        } else if (normalizedConfirm !== 'DELETE') {
            throw new Error(isEn ? 'Please type DELETE to confirm account deletion.' : 'Vui lòng nhập DELETE để xác nhận xóa tài khoản.');
        }

        // Thu thập toàn bộ công thức & media của user để dọn sạch
        const userRecipes = await Recipe.find({ author: userId }).select('_id image video').lean();
        const recipeIds = userRecipes.map((r) => r._id);

        const mediaDeletes = [];
        if (user.image) {
            mediaDeletes.push(deleteMediaAsset(user.image));
        }
        for (const recipe of userRecipes) {
            if (recipe.image) mediaDeletes.push(deleteMediaAsset(recipe.image));
            if (recipe.video) mediaDeletes.push(deleteMediaAsset(recipe.video));
        }
        await Promise.allSettled(mediaDeletes);

        await Promise.all([
            recipeIds.length > 0
                ? Collection.updateMany({ recipes: { $in: recipeIds } }, { $pull: { recipes: { $in: recipeIds } } })
                : Promise.resolve(),
            Collection.deleteMany({ owner: userId }),
            UserProfile.deleteMany({ user: userId }),
            PantryItem.deleteMany({ user: userId }),
            RecipeHistory.deleteMany({ user: userId }),
            Notification.deleteMany({
                $or: [
                    { recipient: userId },
                    ...(recipeIds.length > 0 ? [{ targetId: { $in: recipeIds } }] : []),
                ],
            }),
            Otp.deleteMany({ email: user.email }),
            Recipe.deleteMany({ author: userId }),
            User.findByIdAndDelete(userId),
        ]);

        return {
            success: true,
            message: isEn ? 'Your account and associated data have been permanently deleted.' : 'Tài khoản và dữ liệu liên quan đã được xóa vĩnh viễn.',
        };
    },

    async getAiQuota(userId) {
        return getAiQuotaForUser(userId);
    },

    async upgradeUserToPro(userId, lang = 'vi') {
        const isEn = lang === 'en';
        const updatedUser = await User.findByIdAndUpdate(
            userId,
            {
                $set: {
                    plan: 'pro',
                    planExpiresAt: null,
                    aiUsageCount: 0,
                    aiUsageDate: null
                }
            },
            { new: true }
        ).select('-password');

        if (!updatedUser) {
            throw new Error(isEn ? 'Account not found.' : 'Không tìm thấy tài khoản.');
        }

        const quota = buildQuotaSnapshot(updatedUser);
        return {
            success: true,
            message: isEn ? 'Upgraded to Pro plan successfully!' : 'Nâng cấp gói Pro thành công!',
            data: quota,
            aiQuota: quota
        };
    }
};

module.exports = AuthService;