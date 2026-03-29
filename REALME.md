# 📺 YT Remote Pro - Real-time YouTube Controller

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Node.js](https://img.shields.io/badge/Node.js-43853D?style=for-the-badge&logo=node.js&logoColor=white)
![WebSocket](https://img.shields.io/badge/WebSocket-010101?style=for-the-badge&logo=socket.io&logoColor=white)
![JavaScript](https://img.shields.io/badge/Vanilla_JS-F7DF1E?style=for-the-badge&logo=javascript&logoColor=black)

**YT Remote Pro** là một hệ thống điều khiển YouTube từ xa theo thời gian thực (Real-time). Dự án cho phép người dùng sử dụng điện thoại di động (Android/iOS) như một chiếc Smart Remote để điều khiển trực tiếp tab YouTube đang mở trên trình duyệt máy tính mà không cần trỏ chuột.

Dự án được thiết kế với kiến trúc **Zero-Dependency** ở phía người dùng cuối (chỉ sử dụng Vanilla JS cho Extension) và giao diện Minimalism tối giản, tối ưu trải nghiệm người dùng (UX/UI).

---

## ✨ Tính năng nổi bật (Key Features)

- **🎮 Điều khiển toàn diện:** Play/Pause, Next/Prev video, Tăng/Giảm/Mute âm lượng trực tiếp từ điện thoại.
- **⏩ Tua Video Thời gian thực (Live Seek):** Đồng bộ hóa thanh tiến trình (Slider) giữa PC và điện thoại. Kéo thả Slider trên App để tua video trên PC ngay lập tức với độ trễ cực thấp.
- **🖼️ Live Thumbnail:** Tự động lấy và hiển thị ảnh bìa sắc nét của video đang phát (Hỗ trợ trơn tru cho cả Video thường và YouTube Shorts).
- **🚀 Auto Skip Ad:** Tích hợp nút bấm chuyên dụng để bỏ qua quảng cáo (Skip Ad) ngay khi quảng cáo xuất hiện trên màn hình.
- **🔄 Auto-Reconnect (Chống văng thông minh):** \* Tích hợp `sessionStorage` giúp giữ nguyên mã phòng (Room Code) ngay cả khi người dùng F5/Reload trình duyệt máy tính.
  - Tự động khôi phục kết nối trên App Mobile với lớp kính mờ (Overlay UI) chuyên nghiệp khi có sự cố mạng.
- **🎨 UI/UX Chuẩn Smart Home:** \* Bố cục điều khiển chia 4 phân khu logic, dễ thao tác không cần nhìn.
  - Hỗ trợ chuyển đổi chế độ Sáng/Tối (Light/Dark Theme) mượt mà.

---

## 🏗️ Kiến trúc Hệ thống (Architecture)

Hệ thống hoạt động dựa trên 3 thành phần chính giao tiếp hai chiều qua giao thức **WebSocket**:

1. **Frontend (Mobile App):** Xây dựng bằng `Flutter` (Dart). Đóng vai trò là bộ điều khiển trung tâm (Remote), phát lệnh và hiển thị trạng thái DOM hiện tại của video.
2. **Backend (Relay Server):** Xây dựng bằng `Node.js` & thư viện `ws`. Deploy trên nền tảng đám mây (Fly.dev). Làm nhiệm vụ cầu nối, quản lý session, ghép cặp PC - Điện thoại thông qua mã PIN 4 số và chuyển tiếp dữ liệu.
3. **Client (Chrome Extension):** Viết bằng `Vanilla JavaScript` (Content Script). Được inject trực tiếp vào trang YouTube để đọc trạng thái, thao tác DOM và xử lý sự kiện trình duyệt.

---

## 🚀 Hướng dẫn Cài đặt (Installation)

### 1. Cài đặt Chrome Extension (Trên Máy tính)

1. Tải hoặc clone thư mục chứa mã nguồn Extension của dự án này.
2. Mở trình duyệt Chrome/Edge/Brave, truy cập vào đường dẫn `chrome://extensions/`.
3. Bật chế độ **Developer mode** (Góc trên bên phải màn hình).
4. Chọn **Load unpacked** và trỏ đến thư mục Extension vừa tải.
5. Mở một tab YouTube bất kỳ, mã PIN kết nối sẽ xuất hiện ở góc phải màn hình của bạn.

### 2. Cài đặt Mobile App (Trên Điện thoại)

1. Đảm bảo bạn đã cài đặt môi trường Flutter SDK trên máy.
2. Mở terminal tại thư mục source code Flutter, chạy lệnh cài đặt các thư viện cần thiết:
   ```bash
   flutter pub get
   Xuất file APK để cài đặt lên điện thoại Android:
   ```

Bash
flutter build apk --release
Cài file app-release.apk vào điện thoại, nhập mã PIN 4 số đang hiển thị trên màn hình máy tính và tận hưởng!

3. Khởi chạy Server (Dành cho Developer muốn tự host)
   Server hiện tại đang được host trực tiếp. Nếu bạn muốn chạy local hoặc deploy lên server riêng, vui lòng thực hiện:

Bash
cd server
npm install
npm start
Lưu ý: Nhớ thay đổi biến serverUrl trong cả mã nguồn App Flutter (main.dart) và Extension (content.js) để trỏ về đúng địa chỉ IP/Domain máy chủ mới của bạn.

👨‍💻 Tác giả (Author)
Đặng Thọ Ngọc \* 🎓 Sinh viên ngành Công nghệ Thông tin, Đại học Đông Á.

📍 Nghệ An, Việt Nam.

🏫 Lớp: ST23C.

📫 Liên hệ: ngocdt3102@gmail.com
