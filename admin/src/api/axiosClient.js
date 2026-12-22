import axios from "axios";

// Cấu hình baseURL cho trường hợp deploy tách rời (Vercel -> Render)
export const API_BASE_URL = (import.meta.env.VITE_API_URL || "")
  .trim()
  .replace(/\/+$/, "");

if (API_BASE_URL) {
  axios.defaults.baseURL = API_BASE_URL;
}

export const resolveMediaUrl = (path) => {
  if (!path) return "";
  if (/^(https?:|blob:|data:)/i.test(path)) return path;
  const normalized = path.startsWith("/") ? path : `/${path}`;
  return API_BASE_URL ? `${API_BASE_URL}${normalized}` : normalized;
};

export const DEFAULT_AVATAR_URL = resolveMediaUrl("/uploads/default.png");

// Tự động đính kèm admin token vào mọi request của axios
axios.interceptors.request.use(
  (config) => {
    const token =
      localStorage.getItem("admin_token") ||
      sessionStorage.getItem("admin_token");
    if (token && !config.headers["x-access-token"]) {
      config.headers["x-access-token"] = token;
    }
    return config;
  },
  (error) => Promise.reject(error)
);

export default axios;
