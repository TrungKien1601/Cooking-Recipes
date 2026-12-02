import { createContext } from "react";

export const LanguageContext = createContext(null);

export const translations = {
  en: {
    // Sidebar
    navDashboard: "Dashboard",
    navTags: "Tags",
    navIngredients: "Ingredients",
    navRecipes: "Recipes",
    navPantries: "Pantries",
    navProductCache: "AI Barcode Cache",
    navUsers: "Users",
    navActivityLog: "Activity Log",
    navMenu: "Content Management",
    navOthers: "System Admin",

    // Auth
    signInTitle: "Sign In",
    signInSubtitle: "Enter your email and password to access the admin panel",
    emailLabel: "Email",
    passwordLabel: "Password",
    passwordPlaceholder: "Enter your password",
    rememberMe: "Keep me logged in",
    forgotPassword: "Forgot password?",
    signInBtn: "Sign In",
    signInMissing: "Please enter both email and password.",
    signInServerError: "Unable to connect to the server.",

    // Header & Dropdown
    accountSettings: "Account Settings",
    signOut: "Sign Out",
    notificationsTitle: "Notifications",
    markAllRead: "Mark all read",
    noNotifications: "No new notifications",
    newRecipeNoti: "New Recipe",
    newUserNoti: "New User",
    viewAll: "View All",

    // Dashboard Home & Widgets
    dashboardTitle: "Dashboard",
    dashboardDesc: "Overview and analytics",
    totalUsers: "Total Users",
    totalRecipes: "Total Recipes",
    pendingModeration: "Pending Review",
    totalIngredients: "Total Ingredients",
    chartTitle: "Content & User Growth",
    chartSubtitle: "Monthly new registrations and recipes this year",
    newUsersSeries: "New Users",
    newRecipesSeries: "New Recipes",
    months: ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"],
    difficultyTitle: "Difficulty Breakdown",
    difficultySubtitle: "Distribution of recipe difficulty levels",
    totalDishes: "Total",
    dishesUnit: "recipes",
    analyzingData: "Analyzing data...",
    noRecipeData: "No recipe data available",
    easy: "Easy",
    medium: "Medium",
    hard: "Hard",

    // Pending Recipes Widget
    pendingRecipesTitle: "Pending Recipes",
    pendingRecipesSubtitle: "Quick moderation with automatic author notification",
    colRecipe: "Recipe",
    colAuthor: "Author",
    colStatus: "Status",
    colQuickAction: "Quick Action",
    loadingData: "Loading data...",
    noPendingRecipes: "No recipes currently pending review.",
    anonymous: "Anonymous",
    servingsUnit: "servings",
    minsShort: "m",
    approveBtn: "Approve",
    approveTitle: "Approve recipe",
    rejectBtn: "Reject",
    rejectTitle: "Reject recipe",
    rejectModalTitle: "Reject Recipe",
    dishLabel: "Recipe:",
    rejectPlaceholder: "Enter rejection reason to notify the author...",
    cancelBtn: "Cancel",
    processing: "Processing...",
    confirmRejectBtn: "Confirm Rejection",
    statusUpdateError: "Failed to update status",
    rejectPresets: [
      "Missing or unclear ingredient quantities",
      "Blurry or mismatched dish image",
      "Cooking steps are incomplete or unclear",
      "Duplicate recipe content",
    ],
  },
  vi: {
    // Sidebar
    navDashboard: "Tổng quan",
    navTags: "Thẻ",
    navIngredients: "Nguyên liệu",
    navRecipes: "Công thức",
    navPantries: "Tủ lạnh",
    navProductCache: "Kho mã vạch AI",
    navUsers: "Người dùng",
    navActivityLog: "Hoạt động hệ thống",
    navMenu: "Menu",
    navOthers: "Khác",

    // Auth
    signInTitle: "Đăng Nhập",
    signInSubtitle: "Nhập đầy đủ email và mật khẩu để truy cập",
    emailLabel: "Email",
    passwordLabel: "Mật khẩu",
    passwordPlaceholder: "Nhập mật khẩu của bạn",
    rememberMe: "Ghi nhớ đăng nhập",
    forgotPassword: "Quên mật khẩu?",
    signInBtn: "Đăng nhập",
    signInMissing: "Vui lòng nhập đầy đủ email và mật khẩu!",
    signInServerError: "Có lỗi xảy ra từ server",

    // Header & Dropdown
    accountSettings: "Cài đặt tài khoản",
    signOut: "Đăng xuất",
    notificationsTitle: "Thông báo",
    markAllRead: "Đọc tất cả",
    noNotifications: "Không có thông báo mới",
    newRecipeNoti: "Công thức mới",
    newUserNoti: "Người dùng mới",
    viewAll: "Xem tất cả",

    // Dashboard Home & Widgets
    dashboardTitle: "Tổng quan",
    dashboardDesc: "Trang tổng quan thông tin",
    totalUsers: "Tổng người dùng",
    totalRecipes: "Tổng công thức",
    pendingModeration: "Chờ xét duyệt",
    totalIngredients: "Tổng nguyên liệu",
    chartTitle: "Tăng trưởng nội dung & Người dùng",
    chartSubtitle: "Thống kê số lượng tạo mới theo từng tháng trong năm nay",
    newUsersSeries: "Người dùng mới",
    newRecipesSeries: "Công thức mới",
    months: [
      "Tháng 1", "Tháng 2", "Tháng 3", "Tháng 4", "Tháng 5", "Tháng 6",
      "Tháng 7", "Tháng 8", "Tháng 9", "Tháng 10", "Tháng 11", "Tháng 12",
    ],
    difficultyTitle: "Phân bố độ khó",
    difficultySubtitle: "Tỷ lệ các mức độ chế biến món ăn",
    totalDishes: "Tổng món",
    dishesUnit: "món",
    analyzingData: "Đang phân tích dữ liệu...",
    noRecipeData: "Chưa có dữ liệu món ăn",
    easy: "Dễ",
    medium: "Trung bình",
    hard: "Khó",

    // Pending Recipes Widget
    pendingRecipesTitle: "Công thức chờ duyệt",
    pendingRecipesSubtitle: "Duyệt nhanh bài đóng góp và tự động báo về cho người dùng",
    colRecipe: "Công thức",
    colAuthor: "Người tạo",
    colStatus: "Tình trạng",
    colQuickAction: "Duyệt nhanh",
    loadingData: "Đang tải dữ liệu...",
    noPendingRecipes: "Không có công thức nào đang chờ duyệt.",
    anonymous: "Ẩn danh",
    servingsUnit: "người",
    minsShort: "p",
    approveBtn: "Duyệt",
    approveTitle: "Duyệt món ăn",
    rejectBtn: "Từ chối",
    rejectTitle: "Từ chối món ăn",
    rejectModalTitle: "Từ chối công thức",
    dishLabel: "Món:",
    rejectPlaceholder: "Nhập lý do từ chối để gửi thông báo cho tác giả...",
    cancelBtn: "Hủy",
    processing: "Đang xử lý...",
    confirmRejectBtn: "Xác nhận từ chối",
    statusUpdateError: "Lỗi cập nhật trạng thái",
    rejectPresets: [
      "Thiếu định lượng nguyên liệu rõ ràng",
      "Hình ảnh món ăn mờ hoặc không khớp nội dung",
      "Các bước hướng dẫn chưa chi tiết, khó làm theo",
      "Nội dung bị trùng lặp với công thức có sẵn",
    ],
  },
};

export const translateStatus = (status, lang) => {
  if (lang !== "en") return status;
  if (status === "Chờ duyệt") return "Pending";
  if (status === "Đã duyệt") return "Approved";
  if (status === "Từ chối") return "Rejected";
  return status;
};

export const translateDifficulty = (difficulty, lang) => {
  if (lang !== "en") return difficulty;
  if (difficulty === "Dễ") return "Easy";
  if (difficulty === "Trung bình") return "Medium";
  if (difficulty === "Khó") return "Hard";
  return difficulty;
};
