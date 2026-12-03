import axios from "axios";

// Cấu hình baseURL cho trường hợp deploy tách rời (Vercel -> Render)
const apiBaseUrl = import.meta.env.VITE_API_URL?.trim();
if (apiBaseUrl) {
  axios.defaults.baseURL = apiBaseUrl.replace(/\/+$/, "");
}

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
