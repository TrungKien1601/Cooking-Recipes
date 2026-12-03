# 🍳 Cooking Recipes App — Trợ lý Ẩm thực & Quản lý Tủ lạnh Thông minh

![Banner](https://placehold.co/800x400/568C4C/FFFFFF?text=Cooking+Recipes+App)

> Hệ sinh thái ứng dụng ẩm thực thông minh gồm **Mobile App (Flutter)**, **Backend API (Node.js/Express)** và **Web Admin Dashboard (React/Vite)** tích hợp **Google Gemini 2.5 Flash**, **Roboflow Vision**, và **Cloudinary Media Storage**.

---

## ✨ Tính năng nổi bật

### 📱 Mobile App (`user/`)
* 🤖 **Quét nguyên liệu & Mã vạch bằng AI:** Nhận diện nguyên liệu từ ảnh chụp (kết hợp Roboflow object detection + Gemini 2.5 Flash) và quét mã vạch sản phẩm (OpenFoodFacts + ProductCache + Gemini fallback).
* 🧊 **Quản lý tủ lạnh (Pantry):** Theo dõi hạn sử dụng nguyên liệu với cảnh báo trực quan theo trạng thái (còn hạn / sắp hết hạn / hết hạn).
* 💡 **Gợi ý món ăn & Thực đơn cá nhân hóa:** Đề xuất món ăn từ nguyên liệu sẵn có trong tủ lạnh và lập thực đơn khảo sát theo chỉ số cơ thể/mục tiêu dinh dưỡng.
* 📊 **Phân tích dinh dưỡng tự động:** Tính toán Calo và Macros (Protein, Carbs, Fat, Sodium, Sugars) cho từng khẩu phần ăn.
* 👨‍🍳 **Chế độ nấu ăn (Cooking Mode) & Danh sách đi chợ:** Hướng dẫn từng bước kèm bộ đếm hẹn giờ nấu ăn, video hướng dẫn và danh sách mua sắm lưu cục bộ.
* 🌐 **Đa ngôn ngữ & Cộng đồng:** Hỗ trợ tiếng Việt / tiếng Anh (`l10n`), đăng nhập Email/JWT hoặc Google Sign-In, xác thực OTP qua Gmail, lưu công thức (Bookmark), đăng công thức mới và nhận thông báo duyệt bài.

### 🖥️ Web Admin Dashboard (`admin/`)
* 📈 **Dashboard thống kê trực quan:** Biểu đồ tổng hợp công thức, độ khó, người dùng và danh sách bài chờ duyệt bằng MongoDB Aggregation & ApexCharts.
* ✅ **Kiểm duyệt công thức nhanh:** Duyệt hoặc từ chối công thức (kèm lý do) ngay trên bảng/modal và tự động gửi thông báo về Mobile App của tác giả.
* 👥 **Quản lý người dùng & Khóa tài khoản (Ban/Unban):** Tìm kiếm, lọc, phân trang server-side và khóa/mở khóa tài khoản người dùng.
* 🗂️ **Quản lý dữ liệu hệ thống:** Quản lý Nguyên liệu gốc (`Ingredients`), Thẻ phân loại (`Tags`), Kho tủ lạnh (`Pantries`), Bộ nhớ đệm sản phẩm AI/Barcode (`ProductCache`), Lịch sử thao tác (`ActivityLog`) và Trung tâm thông báo (`Notifications`).

### ⚙️ Backend API (`server/`)
* 🔐 **Bảo mật & Phân quyền:** JWT authentication, Google OAuth verification (`google-auth-library`), RBAC middleware (`adminAuth`), OTP reset mật khẩu qua Gmail (`nodemailer`) và giới hạn tần suất request (`express-rate-limit`).
* ☁️ **Lưu trữ Media Hybrid (Cloudinary + Local Fallback):** Hỗ trợ upload ảnh và video lên Cloudinary (kèm endpoint cấp chữ ký upload trực tiếp `/api/utils/cloudinary-signature`) và tự động fallback về `public/uploads/` & `public/videos/` khi chưa cấu hình biến môi trường Cloudinary.
* 🧠 **AI Structured Outputs:** Chuẩn hóa JSON output từ `gemini-2.5-flash` qua `responseSchema` cho nhận diện ảnh, barcode, phân tích dinh dưỡng và lập thực đơn.

---

## 🏗️ Cấu trúc dự án

```text
Cooking-Recipes/
├── server/          # Backend REST API (Node.js, Express 5, MongoDB, Gemini AI, Cloudinary)
├── admin/           # Web Admin Dashboard (React 18, Vite 6, Tailwind CSS)
├── user/            # Mobile App (Flutter / Dart)
└── README.md
```

---

## 🛠️ Công nghệ sử dụng

| Thành phần | Công nghệ chính |
| :--- | :--- |
| **Mobile App (`user/`)** | Flutter & Dart (`>= 3.4.0`), `provider`, `go_router`, `dio`, `flutter_dotenv`, `google_sign_in`, `mobile_scanner`, `barcode_scanner`, `sqflite`, `video_player`, `youtube_player_flutter`, `flutter_localizations` (`vi`/`en`) |
| **Admin Web (`admin/`)** | React 18, Vite 6, Tailwind CSS, React Router 7, Axios, ApexCharts, FullCalendar, ESLint |
| **Backend (`server/`)** | Node.js, Express 5, MongoDB & Mongoose, `@google/generative-ai` (Gemini 2.5 Flash), Roboflow API, Cloudinary, Multer, JWT, Bcrypt, Nodemailer, Express Rate Limit |

---

## 🚀 Hướng dẫn cài đặt & Chạy Local

### Yêu cầu hệ thống
* **Node.js** `>= 18.x` & **npm**
* **Flutter SDK** (`>= 3.4.0`) & Android Studio / Emulator (hoặc thiết bị thật)
* **MongoDB** (Local hoặc MongoDB Atlas)
* API Keys: Google AI Studio (`GEMINI_API_KEY`), Gmail App Password (gửi OTP), và tùy chọn Cloudinary / Roboflow / Google Custom Search

---

### 1. Cài đặt & Chạy Backend (`server/`)

```bash
cd server
npm install
```

Tạo file `server/.env` dựa theo file mẫu [server/.env.example](server/.env.example):

```env
PORT=3000
MONGODB_URI=mongodb+srv://<user>:<password>@<cluster>/<database>
JWT_SECRET=your_jwt_secret
JWT_EXPIRES=7d

# Gmail OTP (dùng App Password 16 ký tự từ Google Account)
EMAIL_USER=your_email@gmail.com
EMAIL_PASS=your_app_password

# AI & Search
GEMINI_API_KEY=your_gemini_api_key
GEMINI_MODEL=gemini-3.8-flash
GEMINI_FALLBACK_MODEL=gemini-3.5-flash-lite
GOOGLE_API_KEY=your_google_api_key
GOOGLE_CX_ID=your_google_cx_id
ROBOFLOW_API_KEY=your_roboflow_api_key
ROBOFLOW_MODEL_ID=your_roboflow_model_id

# Ngôn ngữ mặc định backend ('en' hoặc 'vi')
APP_DEFAULT_LANG=en

# Cloudinary (tùy chọn - để trống sẽ tự động lưu local vào public/uploads và public/videos)
CLOUDINARY_CLOUD_NAME=your_cloud_name
CLOUDINARY_API_KEY=your_api_key
CLOUDINARY_API_SECRET=your_api_secret
```

Khởi động server (local dev dùng `npm run dev`, production dùng `npm start`):

```bash
npm run dev   # Chạy với nodemon (tự reload khi sửa code)
# hoặc:
npm start     # Chạy node index.js (dùng khi deploy Render / Docker)
```

Server chạy mặc định tại `http://localhost:3000` với các nhóm route chính:
* `/api/admin` — API quản trị (Admin Dashboard)
* `/api/auth` — Đăng ký, đăng nhập, OTP, hồ sơ người dùng
* `/api` — Quét ảnh, mã vạch, tủ lạnh (Pantry), gợi ý món ăn
* `/api/recipes` — Công thức nấu ăn, bộ sưu tập, video
* `/api/utils` — Tiện ích tìm ảnh & ký upload trực tiếp Cloudinary (`/api/utils/cloudinary-signature`)

---

### 2. Cài đặt & Chạy Web Admin (`admin/`)

```bash
cd admin
npm install
npm run dev
```

* Mở trình duyệt truy cập: `http://localhost:4000/admin/signin` (có nút chuyển đổi nhanh **EN / VI** trên thanh Header).
* Build production / kiểm tra lint:
  ```bash
  npm run lint
  npm run build
  ```

---

### 3. Cài đặt & Chạy Mobile App (`user/`)

```bash
cd user
flutter pub get
```

Copy `user/.env.example` thành `user/.env` và trỏ `BASE_URL` tới địa chỉ Backend API (IP LAN hoặc URL ngrok khi chạy trên máy thật, hoặc `http://10.0.2.2:3000/api` cho Android Emulator):

```env
BASE_URL=http://10.0.2.2:3000/api
```

Chạy ứng dụng:

```bash
flutter run
```

---

## 🐳 Triển khai nhanh bằng 1 lệnh (Docker Compose)

Dự án đã cấu hình sẵn [docker-compose.yml](docker-compose.yml), [server/Dockerfile](server/Dockerfile), [admin/Dockerfile](admin/Dockerfile) và [admin/nginx.conf](admin/nginx.conf) (reverse-proxy `/api`, `/uploads`, `/videos` sang backend):

```bash
# 1. Tạo file môi trường server từ bản mẫu
cp server/.env.example server/.env

# 2. Khởi chạy đồng thời MongoDB + Backend API + Web Admin
docker compose up --build -d
```

* **Web Admin Dashboard:** `http://localhost:4000/admin/signin`
* **Backend API:** `http://localhost:3000`
* *(Nếu dùng MongoDB container đi kèm trong Docker thay vì MongoDB Atlas, đặt `MONGODB_URI=mongodb://mongo:27017/cooking_recipes` trong `server/.env`.)*

---

## ☁️ Deploy bản Demo Live miễn phí (Render + Vercel)

* **Backend (`server/`) trên Render:** Cấu hình sẵn tại [render.yaml](render.yaml) (Root Directory `server`, Start `npm start`, Health Check `/health`). Điền đủ biến môi trường (`MONGODB_URI`, `JWT_SECRET`, `GEMINI_API_KEY`, `CLOUDINARY_*` để không mất ảnh/video khi Render sleep).
* **Admin Dashboard (`admin/`) trên Vercel:** Cấu hình SPA rewrite sẵn tại [admin/vercel.json](admin/vercel.json) (Root Directory `admin`, Output `dist`). Thêm biến `VITE_API_URL=https://<ten-app-render>.onrender.com` trong Vercel Environment Variables.
* **Nạp dữ liệu Demo Tiếng Anh (dành cho Demo Quốc tế / Upwork):**
  ```bash
  cd server
  npm run seed:demo-en
  ```
  *(Tạo bộ công thức/nguyên liệu/tags tiếng Anh cùng 3 tài khoản demo gồm `admin.demo@cookingrecipes.ai`, `mod.demo@cookingrecipes.ai`, `user.demo@cookingrecipes.ai`.)*

---

## 📮 Tài liệu API (Postman Collection)

Import file [docs/CookingRecipes.postman_collection.json](docs/CookingRecipes.postman_collection.json) vào Postman để test nhanh toàn bộ endpoint (Auth, OTP, AI Scan, Pantry, Nutrition Analysis, Cloudinary Signature, Admin Dashboard & Moderation).

* Hỗ trợ đa ngôn ngữ API theo thứ tự: `?lang=en|vi` → `x-lang` header → `Accept-Language` → `APP_DEFAULT_LANG`.
* Endpoint duyệt bài `/api/admin/recipe/:id/status` chấp nhận cả giá trị tiếng Anh (`Pending`, `Approved`, `Rejected`) lẫn tiếng Việt (`Chờ duyệt`, `Đã duyệt`, `Từ chối`).

---

## 📸 Ảnh chụp màn hình (Screenshots)

| Trang chủ | Quản lý tủ lạnh | Gợi ý AI |
| :---: | :---: | :---: |
| <img src="link_anh_trang_chu.jpg" width="200"/> | <img src="link_anh_tu_lanh.jpg" width="200"/> | <img src="link_anh_ai.jpg" width="200"/> |

*(Cập nhật đường dẫn ảnh chụp màn hình thực tế của ứng dụng và Admin Dashboard tại đây)*

---

## 👥 Nhóm phát triển

* **Nguyễn Trung Kiên** — *Developer* — [TrungKien1601](https://github.com/TrungKien1601)
* **Lương Nhật Quang** — *Developer*

Đồ án tốt nghiệp — Trường Đại học Văn Lang.

---

## 📄 Giấy phép (License)
Dự án này được cấp phép theo giấy phép MIT - xem file [LICENSE](LICENSE) để biết thêm chi tiết.
