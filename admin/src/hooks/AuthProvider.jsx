import { createContext, useContext, useState, useEffect, useLayoutEffect, useCallback } from "react";
import axios from "axios";
import { useNavigate } from "react-router";

const AuthContext = createContext(null);

export const AuthProvider = ({ children }) => {
  const [user, setUser] = useState(null);
  const [loading, setLoading] = useState(true);
  const navigate = useNavigate();

  const logoutAction = useCallback(() => {
    setUser(null);
    localStorage.removeItem("admin_token");
    sessionStorage.removeItem("admin_token");
    if (window.location.pathname !== "/admin/signin") {
      navigate("/admin/signin", { replace: true });
    }
  }, [navigate]);

  const loadUser = useCallback(async () => {
    const token = localStorage.getItem("admin_token") || sessionStorage.getItem("admin_token");
    if (!token) {
      setLoading(false);
      return;
    }

    try {
      const res = await axios.get('/api/admin/auth/me', {
        headers: { 'x-access-token': token }
      });
      if (res.data.success) {
        setUser(res.data.user);
      } else {
        logoutAction();
      }
    } catch (err) {
      console.error("Token lỗi hoặc hết hạn", err);
      logoutAction();
    } finally {
      setLoading(false);
    }
  }, [logoutAction]);

  const reloadUser = async () => {
    await loadUser();
  };

  useEffect(() => {
    loadUser();
  }, [loadUser]);

  const loginAction = async (token, userData, isRemember) => {
    const storage = isRemember ? localStorage : sessionStorage;
    storage.setItem('admin_token', token);

    if (isRemember) sessionStorage.removeItem('admin_token');
    else localStorage.removeItem('admin_token');

    setUser(userData);
    navigate('/admin');
  };

  useLayoutEffect(() => {
    const authInterceptor = axios.interceptors.response.use(
      (response) => response,
      (error) => {
        const status = error.response?.status;
        const reqUrl = error.config?.url || "";
        // Chỉ tự động đăng xuất khi token hết hạn hoặc không có quyền truy cập trang quản trị
        // Không logout khi gọi reset-password hoặc change-role báo 403 nghiệp vụ cụ thể nếu đang đăng nhập hợp lệ
        if (
          status === 401 &&
          !reqUrl.includes('/signin') &&
          !reqUrl.includes('/send-otp') &&
          !reqUrl.includes('/verify-otp') &&
          !reqUrl.includes('/reset-password')
        ) {
          logoutAction();
        } else if (status === 403 && reqUrl.includes('/auth/me')) {
          logoutAction();
        }
        return Promise.reject(error);
      }
    );

    return () => {
      axios.interceptors.response.eject(authInterceptor);
    };
  }, [logoutAction]);

  return (
    <AuthContext.Provider value={{ user, loading, loginAction, logoutAction, reloadUser }}>
      {!loading && children}
    </AuthContext.Provider>
  );
};

export const useAuth = () => useContext(AuthContext);
