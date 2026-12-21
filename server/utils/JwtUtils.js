const jwt = require('jsonwebtoken');
const User = require('../models/User');

const JwtUtil = {
    genToken(userData) {
        const payload = {
            _id: userData._id,
            email: userData.email,
            role: {
                _id: userData.role._id,
                roleName: userData.role.roleName
            },
        };

        const token = jwt.sign(
            payload,
            process.env.JWT_SECRET,
            { expiresIn: process.env.JWT_EXPIRES }
        );
        return token;
    },

    checkToken(req, res, next) {
        let token = req.headers['x-access-token'] || req.headers['authorization'];

        if (!token) {
            return res.status(401).json({
                success: false,
                message: 'Auth token is not supplied'
            });
        }

        if (token.startsWith('Bearer ')) {
            token = token.slice(7, token.length);
        }

        if (token) {
            jwt.verify(token, process.env.JWT_SECRET, async (err, decoded) => {
                if (err) {
                    return res.status(401).json({
                        success: false,
                        message: 'Token is not valid or has expired'
                    });
                }
                try {
                    if (decoded?._id) {
                        const userStatus = await User.findById(decoded._id)
                            .select('isBlocked blockedReason')
                            .lean();
                        if (userStatus?.isBlocked) {
                            return res.status(403).json({
                                success: false,
                                message: `Tài khoản của bạn đã bị khóa.${userStatus.blockedReason ? ' Lý do: ' + userStatus.blockedReason : ''}`
                            });
                        }
                    }
                    req.decoded = decoded;
                    next();
                } catch (_) {
                    req.decoded = decoded;
                    next();
                }
            });
        }
    },

    /**
     * Middleware đọc token tùy chọn (cho các route Guest như /scan/* khi Mobile đã đăng nhập vẫn đếm được quota)
     */
    checkTokenOptional(req, res, next) {
        let token = req.headers['x-access-token'] || req.headers['authorization'];
        if (!token) return next();

        if (token.startsWith('Bearer ')) {
            token = token.slice(7, token.length);
        }

        jwt.verify(token, process.env.JWT_SECRET, (err, decoded) => {
            if (!err && decoded) {
                req.decoded = decoded;
            }
            return next();
        });
    }
};
module.exports = JwtUtil;
