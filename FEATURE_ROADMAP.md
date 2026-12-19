# Lộ Trình Phát Triển Chức Năng — QR Ticket App

Tài liệu này tổng hợp hiện trạng dự án `qr_ticket` và danh sách các chức năng cần bổ sung tiếp theo (kèm checklist theo dõi tiến độ).

---

## 0. Các chức năng cốt lõi đã hoàn thành

- [x] **Authentication & RBAC (Xác thực & Phân quyền 3 vai trò):** Đăng ký, đăng nhập, đăng xuất với JWT cho `PARTICIPANT`, `ORGANIZER`, `ADMIN`.
- [x] **Participant (Người tham gia):** Khám phá sự kiện, tìm kiếm theo từ khóa & lọc theo danh mục, xem chi tiết sự kiện, đặt vé, xem danh sách đơn đặt vé, hủy đặt vé (trước 24h), xem mã QR vé, yêu thích sự kiện (Favorites).
- [x] **Organizer (Ban tổ chức):** Dashboard quản lý sự kiện, tạo/sửa/công bố/hủy sự kiện & loại vé, quét QR Check-in (trong khung giờ hợp lệ), lịch sử Check-in, thống kê sự kiện & danh sách người tham dự.
- [x] **Admin (Quản trị viên):** Dashboard tổng quan hệ thống, quản lý danh mục, quản lý Organizer, quản lý Participant, xem danh sách toàn bộ sự kiện.
- [x] **Hồ sơ cá nhân & Đổi mật khẩu (User Profile & Change Password):** Xem hồ sơ, cập nhật họ tên (đồng bộ phiên đăng nhập), đổi mật khẩu cho cả 3 vai trò.

---

## 1. Nhóm A — Ưu tiên làm trước (Lấp lỗ hổng nghiệp vụ hiện có)

- [x] **1. Tự động chuyển sự kiện hết hạn sang `COMPLETED` (Scheduled Job)**
  - **Mô tả:** Dùng `@Scheduled` ở Backend để tự động quét và chuyển các sự kiện `PUBLISHED` đã quá `endTime` sang trạng thái `COMPLETED`.
  - **Giá trị:** Giúp bộ lọc "Đã kết thúc" trên giao diện Admin/Organizer hoạt động thực tế, tránh hiển thị sự kiện cũ.
  - **Phạm vi:** Backend (`EventRepository`, `EventStatusScheduler`, bật `@EnableScheduling`).

- [x] **2. Màn hình "Ví vé QR của tôi" (`My Tickets`) cho Participant**
  - **Mô tả:** Khai thác API `GET /api/tickets` có sẵn ở Backend để hiển thị trực tiếp danh sách từng vé kèm tên sự kiện, thời gian diễn ra và bộ lọc trạng thái (`VALID`, `USED`, `CANCELLED`).
  - **Giá trị:** Người tham gia mở nhanh mã QR tại cổng check-in chỉ với 1 chạm, không cần đi vòng qua từng đơn đặt vé.
  - **Phạm vi:** Backend (`TicketResponse`, `TicketRepository`, `TicketService`, `TicketController`) + Frontend (`MyTicketsScreen`, `TicketQrScreen`).

- [x] **3. Thanh điều hướng dưới đáy (`BottomNavigationBar`) cho Participant**
  - **Mô tả:** Thay thế cụm nhiều icon trên AppBar của màn hình danh sách sự kiện bằng thanh điều hướng 4 tab: **Khám phá • Yêu thích • Vé của tôi • Hồ sơ**.
  - **Giá trị:** Giao diện gọn gàng, chuẩn trải nghiệm ứng dụng di động (Mobile UX).
  - **Phạm vi:** Frontend (`ParticipantHomeScreen` với `IndexedStack` + Material 3 `NavigationBar`).

- [x] **4. Quyền Admin kiểm duyệt & hủy sự kiện vi phạm (Admin Event Moderation)**
  - **Mô tả:** Bổ sung API `PATCH /api/admin/events/{id}/cancel` và nút thao tác trên màn hình quản lý sự kiện của Admin; tự động hủy các booking/vé liên quan và hoàn lại tồn kho vé (dùng chung `EventCancellationService` cho cả Organizer và Admin).
  - **Giá trị:** Hoàn chỉnh quyền quản trị thực tế của vai trò Admin và đảm bảo đồng bộ dữ liệu vé.
  - **Phạm vi:** Backend (`AdminEventController`, `AdminEventService`, `EventCancellationService`, `EventService`) + Frontend (`AdminEventManagementScreen`).

- [x] **5. Upload ảnh bìa sự kiện (Image Upload) cho Organizer**
  - **Mô tả:** Cho phép Organizer chọn ảnh từ thư viện thiết bị (`image_picker`) và tải lên server thay vì phải dán link `imageUrl` thủ công.
  - **Giá trị:** Tăng tính thực tế và tiện dụng khi tạo/sửa sự kiện.
  - **Phạm vi:** Backend (`OrganizerUploadController`, `FileStorageService`, `WebMvcConfig`) + Frontend (`EventFormScreen`, `AppConfig.resolveImageUrl`).

- [x] **6. Lọc & Sắp xếp sự kiện nâng cao (Advanced Filter & Sort)**
  - **Mô tả:** Mở rộng bộ lọc theo **thời gian** (hôm nay / tuần này / sắp diễn ra), **loại giá** (miễn phí / trả phí) và **sắp xếp** (sắp diễn ra nhất / mới nhất / diễn ra muộn nhất).
  - **Giá trị:** Giúp người dùng tìm đúng sự kiện mong muốn nhanh hơn khi danh sách lớn.
  - **Phạm vi:** Backend (`PublicEventController`, `PublicEventService`, `EventRepository`) + Frontend (`EventListScreen`, `EventFilter`).

---

## 2. Nhóm B — Tính năng nâng cao (Ghi điểm đồ án / Sản phẩm thực tế)

- [ ] **7. Luồng thanh toán & Giữ vé tạm thời (Payment Flow & Seat Reservation)**
  - **Mô tả:** Bổ sung bước thanh toán (VNPay / MoMo Sandbox hoặc thanh toán giả lập) kết hợp trạng thái `PENDING` giữ vé trong 10–15 phút; hết hạn chưa thanh toán sẽ tự động hủy và trả lại số lượng vé.
  - **Giá trị:** Biến "tổng giá trị booking" thành doanh thu thực tế, mô phỏng sát hệ thống bán vé ngoài đời.

- [ ] **8. Thông báo trong app & Gửi Email (Notifications / Email)**
  - **Mô tả:** Gửi email xác nhận kèm mã QR sau khi đặt vé thành công, thông báo khi sự kiện bị hủy hoặc sắp diễn ra (In-app Notification / Spring Mail).
  - **Giá trị:** Tăng độ tin cậy và trải nghiệm chăm sóc người tham gia.

- [ ] **9. Quên mật khẩu (Forgot Password / OTP Email)**
  - **Mô tả:** Cho phép người dùng yêu cầu mã OTP 6 số gửi qua email để đặt lại mật khẩu khi quên.
  - **Giá trị:** Hoàn thiện trọn vẹn luồng xác thực tài khoản.

- [ ] **10. Lưu mã QR về máy (Offline QR) & Chia sẻ sự kiện (Share)**
  - **Mô tả:** Thêm nút lưu ảnh mã QR vào thư viện ảnh điện thoại và nút chia sẻ thông tin sự kiện qua ứng dụng khác.
  - **Giá trị:** Người dùng vẫn quét được vé tại cổng check-in ngay cả khi mất mạng.

- [ ] **11. Đánh giá & Nhận xét sự kiện (Reviews & Ratings)**
  - **Mô tả:** Chỉ cho phép tài khoản có vé `USED` (đã check-in tham dự thật) đánh giá 1–5 sao và viết nhận xét sau khi sự kiện kết thúc.
  - **Giá trị:** Tăng tính tương tác cộng đồng và chống đánh giá ảo.

- [ ] **12. Xuất danh sách người tham dự ra CSV/Excel (Export Attendees)**
  - **Mô tả:** Cho phép Organizer tải file CSV/Excel danh sách người mua vé kèm trạng thái check-in.
  - **Giá trị:** Hỗ trợ đối soát và báo cáo sau sự kiện.

- [x] **13. Biểu đồ thống kê trực quan (Charts)**
  - **Mô tả:** Dùng thư viện `fl_chart` hiển thị biểu đồ cột tổng quan hệ thống, biểu đồ tròn trạng thái sự kiện trên Admin Dashboard và biểu đồ phân bố vé trên màn hình thống kê của Organizer.
  - **Giá trị:** Trực quan hóa dữ liệu, tăng tính chuyên nghiệp cho giao diện quản trị.

---

## 3. Nhóm C — Kỹ thuật, Bảo mật & Đóng gói (Production Readiness)

- [ ] **14. Phân trang (Pagination)**
  - **Mô tả:** Áp dụng `Pageable` (Spring Data) và tải thêm khi cuộn (infinite scroll / load more) cho danh sách sự kiện, booking, attendees.
  - **Giá trị:** Đảm bảo hiệu năng ổn định khi dữ liệu tăng lên hàng nghìn bản ghi.

- [x] **15. Bảo mật cấu hình & Biến môi trường (Environment Variables)**
  - **Mô tả:** Đã chuyển `jwt.secret`, thông tin kết nối MySQL và tài khoản seed Admin trong `application.properties` sang đọc từ biến môi trường (có giá trị mặc định cho local dev) kèm file mẫu `backend/.env.example`.
  - **Giá trị:** Tránh lộ thông tin nhạy cảm khi đưa mã nguồn lên GitHub.

- [ ] **16. Kiểm thử tự động (Unit Test & Integration Test)**
  - **Mô tả:** Viết test tự động cho các nghiệp vụ quan trọng nhất:
    - Backend: `BookingService` (đặt vé đồng thời, hủy vé trước/sau 24h), `CheckInService` (quét trùng, quét sớm > 4h, quét sai Organizer).
    - Frontend: Widget test cho các màn hình chính (Login, EventList, Profile, Booking).

- [ ] **17. Khởi tạo Git & Dọn dẹp dự án**
  - **Mô tả:** Khởi tạo Git repository ở thư mục gốc, thiết lập `.gitignore` chuẩn cho Java/Flutter và xóa các file thừa không liên quan (`.zip`, file tài liệu ngoài dự án).

---

## 4. Thứ tự triển khai đề xuất (Combo 4 bước gọn nhẹ)

1. **Bước 3:** Mục 1 — Tự động chuyển sự kiện hết hạn sang `COMPLETED` (nhanh, gọn, 100% Backend).
2. **Bước 4:** Mục 2 + 3 — Ví vé QR (`My Tickets`) + `BottomNavigationBar` cho Participant (cải thiện mạnh UI/UX).
3. **Bước 5:** Mục 4 — Quyền Admin hủy sự kiện vi phạm.
4. **Bước 6:** Mục 5 — Upload ảnh bìa sự kiện cho Organizer.

---

## 5. Checklist kiểm tra sau mỗi chức năng

- [ ] **Backend:** Chạy `.\mvnw.cmd test` đạt `BUILD SUCCESS`, không có lỗi biên dịch hay test fail.
- [ ] **Frontend:** Chạy `flutter analyze` đạt `No issues found!` và `flutter test` pass toàn bộ.
- [ ] **Kiểm thử thủ công:** Test đầy đủ luồng chính và các trường hợp biên (**edge cases**) trên từng vai trò liên quan (`PARTICIPANT`, `ORGANIZER`, `ADMIN`).
