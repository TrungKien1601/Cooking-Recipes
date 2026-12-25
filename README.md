# 🍳 Cooking Recipes App — Trợ lý Ẩm thực & Quản lý Tủ lạnh Thông minh

![Cooking Recipes App Banner](docs/screenshots/banner.jpg)

> Hệ sinh thái ứng dụng ẩm thực Việt Nam thông minh gồm **Mobile App (Flutter)**, **Backend API (Node.js/Express)** và **Web Admin Dashboard (React/Vite)** tích hợp **Google Gemini (`gemini-3.8-flash` + fallback `gemini-3.5-flash-lite`)**, **Roboflow Vision**, và **Cloudinary Media Storage**.

---

## 🌐 Live Demo & Tài khoản trải nghiệm

| Thành phần | Nền tảng | Đường dẫn |
| :--- | :--- | :--- |
| **Web Admin Dashboard** | Vercel | https://cooking-recipes-admin.vercel.app/admin/signin |
| **Backend REST API** | Render (Free · Singapore) | https://cooking-recipes-api-9io3.onrender.com (Health: `/health` · 16 món Việt: `/api/recipes?limit=30`) |
| **Mobile App (Android APK)** | Google Drive (`152.2 MB`) | https://drive.google.com/file/d/1gXFAn5-fxUI2rE-ZGngfB2vz6BnD1i0N/view?usp=drivesdk |

| Vai trò | Email | Mật khẩu | Quyền trải nghiệm |
| :--- | :--- | :--- | :--- |
| **Web Admin (Moderator)** | `demo.mod@cookingrecipes.app` | `DemoMod@2026` | Xem thống kê, danh sách & duyệt/từ chối công thức (không xóa dữ liệu hệ thống) |
| **Mobile App (User)** | `demo.user@cookingrecipes.app` | `DemoUser@2026` | Có sẵn khảo sát, thực đơn Việt mẫu & nguyên liệu trong tủ lạnh |

> *Lưu ý:* Backend Render gói Free tự ngủ sau ~15 phút không có truy cập; request đầu tiên sau đó có thể chờ khoảng 30–60 giây để khởi động lại. Bản APK chạy độc lập (`APP_ENV=prod`), không cần cắm cáp hay chạy server local.

---

## ✨ Tính năng nổi bật

### 📱 Mobile App (`user/`)
* 🤖 **Quét nguyên liệu & Mã vạch bằng AI:** Nhận diện nguyên liệu từ ảnh chụp (kết hợp Roboflow object detection + Gemini) và quét mã vạch sản phẩm (OpenFoodFacts + ProductCache + Gemini fallback).
* 🧊 **Quản lý tủ lạnh (Pantry):** Theo dõi hạn sử dụng nguyên liệu với cảnh báo trực quan theo trạng thái (còn hạn / sắp hết hạn / hết hạn).
* 💡 **Khảo sát 10 bước & Thực đơn món Việt cá nhân hóa:** Tính BMI/TDEE/Macro theo mục tiêu và `targetWeight`, trả về mục tiêu lượng nước (`water`), tách rõ bước **Sức khỏe & Dị ứng** (ô nhập gia vị/dị ứng tự do luôn mở cho cả người ăn mặn như *mắm tôm, hành ngò, ớt...*, loại trừ tương hỗ chip `Không có`) và bước **Thói quen & Khẩu vị** ưu tiên vùng miền Việt Nam (`Miền Bắc`, `Miền Trung`, `Miền Nam`, `Miền Tây`, `Tây Nguyên`, `Cơm nhà dân dã`, `Món nước...`).
* 📊 **Phân tích dinh dưỡng tự động:** Tính toán Calo và Macros (Protein, Carbs, Fat, Sodium, Sugars) cho từng khẩu phần ăn (có cache 200 mục và chỉ trừ quota AI khi Gemini thành công).
* 👨‍🍳 **Chế độ nấu ăn (Cooking Mode), Video & Danh sách đi chợ:** Hướng dẫn từng bước kèm bộ đếm hẹn giờ tự động gợi ý thời gian nấu, **16 món ăn Việt Nam có ảnh thật & video YouTube nhúng phát ngay trong app**, và danh sách mua sắm lưu cục bộ.
* 🌐 **Đa ngôn ngữ & Cộng đồng:** Hỗ trợ tiếng Việt / tiếng Anh (`l10n`), đăng nhập Email/JWT, xác thực OTP qua email (Gmail REST API), lưu công thức (Bookmark), đăng công thức mới và nhận thông báo duyệt bài.

### 🖥️ Web Admin Dashboard (`admin/`)
* 📈 **Dashboard thống kê trực quan:** Biểu đồ tổng hợp công thức, độ khó, người dùng và danh sách bài chờ duyệt bằng MongoDB Aggregation & ApexCharts.
* ✅ **Kiểm duyệt công thức nhanh:** Duyệt hoặc từ chối công thức (kèm lý do) ngay trên bảng/modal và tự động gửi thông báo về Mobile App của tác giả.
* 👥 **Quản lý người dùng & Khóa tài khoản (Ban/Unban):** Tìm kiếm, lọc, phân trang server-side, khóa/mở khóa tài khoản và đổi gói Free/Pro.
* 🗂️ **Quản lý dữ liệu hệ thống:** Quản lý Nguyên liệu gốc (`Ingredients`), Thẻ phân loại (`Tags` / `Vùng miền`), Kho tủ lạnh (`Pantries`), Bộ nhớ đệm sản phẩm AI/Barcode (`ProductCache`), Lịch sử thao tác (`ActivityLog`) và Trung tâm thông báo (`Notifications`).
* 🖼️ **Xử lý Media đa môi trường:** Tự động ghép `VITE_API_URL` qua `resolveMediaUrl` & `DEFAULT_AVATAR_URL` trong `src/api/axiosClient.js` khi deploy tách domain trên Vercel.

### ⚙️ Backend API (`server/`)
* 🔐 **Bảo mật & Phân quyền:** JWT authentication, Google OAuth verification (`google-auth-library`), RBAC middleware (`adminAuth`: Administrator / Moderator / User), OTP xác thực & quên mật khẩu qua **Gmail REST API (HTTPS port `443`) / Resend fallback** (tương thích Render Free) và giới hạn tần suất request (`express-rate-limit`).
* ☁️ **Lưu trữ Media Hybrid (Cloudinary + Local Fallback):** Hỗ trợ upload ảnh và video lên Cloudinary (kèm endpoint cấp chữ ký upload trực tiếp `/api/utils/cloudinary-signature`) và tự động fallback về `public/uploads/` & `public/videos/` khi chưa cấu hình biến môi trường Cloudinary.
* 🧠 **AI Structured Outputs & An toàn dị ứng:** Chuẩn hóa JSON output từ `@google/genai` (`gemini-3.8-flash`, auto-fallback `gemini-3.5-flash-lite`) qua `responseSchema`, `systemInstruction`, timeout 20s, lọc dị ứng không dấu mở rộng cả nhóm trong ngoặc (vd: `'Hải sản (Tôm, cua)'` → `hai san`, `tom`, `cua`) trên **cả công thức DB lẫn thực đơn AI sinh ra** và không fallback về món chứa chất gây dị ứng.

---

## 🏗️ Cấu trúc dự án

```text
Cooking-Recipes/
├── server/                       # Backend REST API (Node.js, Express 5, MongoDB, Gemini AI, Cloudinary)
│   ├── config/                   # Cấu hình DB, Cloudinary, Gemini, Multer, Mail
│   ├── controllers/              # Xử lý request (admin/ & user/)
│   ├── middlewares/              # Phân quyền JWT / adminAuth, rateLimiter
│   ├── models/                   # Mongoose schemas
│   ├── routes/                   # Định tuyến API (/api/admin, /api/auth, /api/recipes, /api/utils)
│   ├── scripts/ & seeds/         # Tạo admin (createAdmin) & nạp dữ liệu hệ thống (seedSystem, seedDemoEn)
│   ├── services/                 # Business logic (admin/ & user/)
│   ├── tests/                    # Unit tests backend (`npm test`)
│   ├── utils/                    # Prompt AI, personalization, i18n, JWT, Bcrypt, textNormalize
│   └── .env                      # File biến môi trường thật của Backend (xem mẫu bên dưới)
├── admin/                        # Web Admin Dashboard (React 18, Vite 6, Tailwind CSS, Nginx)
├── user/                         # Mobile App (Flutter / Dart, features/ + core/)
│   ├── lib/core/                 # AppEnv, ApiClient, Localization (AppL10n/DomainLocalizer), Services, Widgets
│   ├── lib/features/             # auth, home, recipe, scan, survey
│   ├── lib/l10n/                 # Bộ dịch đa ngôn ngữ app_vi.arb / app_en.arb
│   ├── test/                     # Unit & Widget tests (`flutter test`)
│   └── .env                      # File biến môi trường thật của Mobile (xem mẫu bên dưới)
├── docs/                         # Postman Collection (`CookingRecipes.postman_collection.json`)
├── docker-compose.yml            # Stack Docker mặc định (cổng 3000 / 4000)
├── docker-compose.staging.yml    # Stack Docker môi trường ảo Test cô lập (cổng 3001 / 4001, MongoDB riêng)
├── render.yaml                   # Render Blueprint tách 2 API: Staging (`dev`) & Production (`main`)
└── README.md
```

---

## 🛠️ Công nghệ sử dụng

| Thành phần | Công nghệ chính |
| :--- | :--- |
| **Mobile App (`user/`)** | Flutter & Dart (`>= 3.4.0`), `provider`, `go_router`, `dio`, `flutter_dotenv`, `google_sign_in`, `mobile_scanner`, `barcode_scanner`, `sqflite`, `video_player`, `youtube_player_flutter`, `flutter_localizations` (`vi`/`en`) |
| **Admin Web (`admin/`)** | React 18, Vite 6, Tailwind CSS, React Router 7, Axios, ApexCharts, FullCalendar, ESLint |
| **Backend (`server/`)** | Node.js, Express 5, MongoDB & Mongoose, `@google/genai` (`gemini-3.8-flash` / `gemini-3.5-flash-lite`), Roboflow API, Cloudinary, Multer, JWT, Bcrypt, Nodemailer, Express Rate Limit |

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

Tạo file `server/.env` (file duy nhất cho Backend) với nội dung mẫu:

```env
# 1. Server, Ngôn ngữ mặc định ('vi' hoặc 'en') & Trọng tâm ẩm thực AI
PORT=3000
NODE_ENV=development
APP_DEFAULT_LANG=vi
AI_CUISINE_FOCUS=Ẩm thực gia đình Việt Nam dân dã, lành mạnh

# 2. Database & Bảo mật JWT (trên Production dùng Cluster/DB & JWT_SECRET riêng!)
MONGODB_URI=mongodb+srv://<user>:<password>@<cluster>/<database>
JWT_SECRET=your_jwt_secret
JWT_EXPIRES=7d

# 3. Gói Free/Pro & Quota AI (đặt ALLOW_DEMO_PRO_UPGRADE=false trên Production)
FREE_AI_DAILY_LIMIT=5
ALLOW_DEMO_PRO_UPGRADE=true

# 4. Gmail OTP (dùng App Password 16 ký tự từ Google Account)
EMAIL_USER=your_email@gmail.com
EMAIL_PASS=your_app_password

# 5. AI & Nhận diện ảnh (Gemini bắt buộc cho tính năng AI; Roboflow tùy chọn)
GEMINI_API_KEY=your_gemini_api_key
GEMINI_MODEL=gemini-3.8-flash
GEMINI_FALLBACK_MODEL=gemini-3.5-flash-lite
ROBOFLOW_API_KEY=your_roboflow_api_key
ROBOFLOW_MODEL_ID=your_roboflow_model_id

# 6. Cloudinary (bắt buộc trên Render/Production; bỏ trống ở local sẽ lưu vào public/uploads & public/videos)
CLOUDINARY_CLOUD_NAME=
CLOUDINARY_API_KEY=
CLOUDINARY_API_SECRET=

# 7. Tùy chọn: Domain CORS Production & Google Image Search dự phòng
# CLIENT_URL=https://your-domain.com
# ADMIN_URL=https://cooking-recipes-admin.vercel.app
# GOOGLE_API_KEY=
# GOOGLE_CX_ID=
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
* Khi chạy local (`vite.config.js`) hoặc Docker (`nginx.conf`), `/api`, `/uploads`, `/videos` được reverse-proxy tự động sang Backend nên không cần tạo `.env`. Khi deploy Admin tách riêng trên Vercel, đặt biến môi trường `VITE_API_URL` (không thêm `/api` ở cuối):
  ```env
  VITE_API_URL=https://cooking-recipes-api-9io3.onrender.com
  ```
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

Tạo file `user/.env` (chỉ cần **1 file `.env` duy nhất** chứa sẵn đường dẫn cho 3 môi trường — không đặt Gemini/DB secret ở Mobile):

```env
# Chọn nhanh môi trường mặc định: dev | staging | prod
APP_ENV=dev

# 1. Test local / Docker ảo (Android Emulator: 10.0.2.2:3000 hoặc 3001; iOS/Web: localhost)
BASE_URL_DEV=http://10.0.2.2:3000/api

# 2. Staging / Ngrok / Render Staging (test trước khi lên Production)
BASE_URL_STAGING=https://cooking-recipes-api-staging.onrender.com/api

# 3. Production (backend thật trên Render)
BASE_URL_PROD=https://cooking-recipes-api-9io3.onrender.com/api

# (Tùy chọn) Bỏ comment nếu muốn ép cứng 1 URL duy nhất:
# BASE_URL=http://10.0.2.2:3000/api
```

Chạy ứng dụng (hoặc đổi nhanh môi trường không cần sửa file):

```bash
flutter run                              # Dùng APP_ENV mặc định trong user/.env
flutter run --dart-define=APP_ENV=dev    # Chạy bản Test local
flutter build apk --release --dart-define=APP_ENV=prod
```

---

## 🐳 Triển khai nhanh bằng 1 lệnh (Docker Compose)

Dự án đã cấu hình sẵn [docker-compose.yml](docker-compose.yml), [server/Dockerfile](server/Dockerfile), [admin/Dockerfile](admin/Dockerfile) và [admin/nginx.conf](admin/nginx.conf) (reverse-proxy `/api`, `/uploads`, `/videos` sang backend):

```bash
# 1. Đảm bảo đã tạo server/.env theo mẫu ở mục 1
# 2. Khởi chạy đồng thời MongoDB + Backend API + Web Admin
docker compose up --build -d
```

* **Web Admin Dashboard:** `http://localhost:4000/admin/signin`
* **Backend API:** `http://localhost:3000`
* *(Nếu dùng MongoDB container đi kèm trong Docker thay vì MongoDB Atlas, đặt `MONGODB_URI=mongodb://mongo:27017/cooking_recipes` trong `server/.env`.)*

---

## ☁️ Deploy bản Live (Render + Vercel)

* **Backend (`server/`) trên Render:** Service Production đang chạy tại https://cooking-recipes-api-9io3.onrender.com (`Root Directory: server`, `Build: npm install`, `Start: npm start`, `Health Check: /health`, Region `Singapore`, Plan `Free`). File [render.yaml](render.yaml) khai báo sẵn Blueprint tách 2 môi trường (`dev` & `main`).
  * Bắt buộc khai báo các biến môi trường bí mật từ `server/.env` (`MONGODB_URI`, `JWT_SECRET`, `EMAIL_USER`, `EMAIL_PASS`, `GEMINI_API_KEY`, `CLOUDINARY_*`, và thêm `ROBOFLOW_API_KEY`, `ROBOFLOW_MODEL_ID` nếu dùng nhận diện ảnh Roboflow).
  * Đặt `APP_DEFAULT_LANG=vi`, `AI_CUISINE_FOCUS=Ẩm thực gia đình Việt Nam dân dã, lành mạnh`, và cho phép `0.0.0.0/0` trên **MongoDB Atlas → Network Access**.
  * Lưu ý: sửa `render.yaml` không tự đồng bộ vào Web Service tạo thủ công — cần cập nhật trực tiếp ở mục **Environment** trên Render Dashboard.
* **Môi trường Test / Ảo cô lập bằng Docker Compose:** Dùng chung key trong `server/.env`, tự động trỏ vào MongoDB riêng (`cooking_recipes_dev`) tại cổng `3001` / `4001`:
  ```bash
  docker compose -f docker-compose.staging.yml up --build -d
  ```
* **Chuyển API Test ↔ Production trên Mobile (`user/`):** chỉ dùng 1 file `user/.env` duy nhất, đổi biến `APP_ENV=dev|staging|prod` trong file hoặc truyền cờ:
  ```bash
  flutter run --dart-define=APP_ENV=dev
  flutter run --dart-define=APP_ENV=staging
  flutter build apk --release --dart-define=APP_ENV=prod
  ```
* **Admin Dashboard (`admin/`) trên Vercel:** Đang chạy tại https://cooking-recipes-admin.vercel.app/admin/signin (cấu hình SPA rewrite tại [admin/vercel.json](admin/vercel.json), `Root Directory: admin`, `Output Directory: dist`, `VITE_API_URL=https://cooking-recipes-api-9io3.onrender.com`).
* **Tạo tài khoản Admin & Nạp dữ liệu:**
  ```bash
  cd server
  npm run create-admin -- --email=admin@yourdomain.com --password=StrongPassword123 --name="Admin"
  npm run seed:system    # Nạp Roles & Tags chuẩn Việt Nam
  npm run seed:demo-en   # (Tùy chọn) Nạp bộ demo tiếng Anh
  ```

---

## ✅ Kiểm thử nhanh (Tests & Checks)

```bash
# Backend unit tests
cd server && npm test

# Web Admin lint & production build
cd admin && npm run lint && npm run build

# Mobile static analysis & unit/widget tests
cd user && dart analyze lib test && flutter test
```

---

## 📮 Tài liệu API (Postman Collection)

Import file [docs/CookingRecipes.postman_collection.json](docs/CookingRecipes.postman_collection.json) vào Postman để test nhanh toàn bộ endpoint (Auth, OTP, AI Scan, Pantry, Nutrition Analysis, Cloudinary Signature, Admin Dashboard & Moderation).

* Hỗ trợ đa ngôn ngữ API theo thứ tự: `?lang=en|vi` → `x-lang` header → `Accept-Language` → `APP_DEFAULT_LANG`.
* Endpoint duyệt bài `/api/admin/recipe/:id/status` chấp nhận cả giá trị tiếng Anh (`Pending`, `Approved`, `Rejected`) lẫn tiếng Việt (`Chờ duyệt`, `Đã duyệt`, `Từ chối`).

---

## 👥 Người phát triển

* **Nguyễn Trung Kiên** — *Developer* 


Đồ án tốt nghiệp — Trường Đại học Văn Lang.

---

## 📄 Giấy phép (License)
Dự án này được cấp phép theo giấy phép MIT - xem file [LICENSE](LICENSE) để biết thêm chi tiết.
