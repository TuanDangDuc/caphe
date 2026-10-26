# Cà Phê

Ứng dụng quản lý nông trại cà phê đa nền tảng, với giao diện Flutter cho điện thoại và desktop, cùng REST API Spring Boot.

## Thiết kế giao diện

App sử dụng bảng màu cà phê và olive từ ảnh tham khảo: nâu cà phê `#582F0E`, nâu rang `#7F4F24`, nâu đất `#936639` và `#A68A64`, be `#B6AD90`, cùng các sắc sage/olive `#C2C5AA`, `#A4AC86`, `#656D4A`, `#414833`, `#333D29`. Nền trắng và thẻ sáng giữ giao diện thoáng, chữ olive đậm dễ đọc; nâu cà phê tạo điểm nhấn, màu đỏ chỉ dành cho thao tác xóa.

## Chạy ứng dụng Flutter

Cài Flutter SDK và nền tảng chạy mong muốn trước. Tại thư mục `app`, tạo các runner nền tảng một lần rồi chạy ứng dụng:

```powershell
cd app
flutter create . --platforms=android,ios,windows,macos,linux
flutter run -d windows
```

Thay `windows` bằng thiết bị hoặc nền tảng có sẵn trong `flutter devices`. Các màn sổ ghi chép hỗ trợ thêm, sửa, xóa từng bản ghi; trang tổng quan cho phép chọn hoặc thêm năm vụ mùa tùy ý và xem biểu đồ thống kê theo tháng. **Sổ ký gửi ảo** theo dõi lượng cà phê còn mở theo đại lý và vụ mùa, tìm phiếu và đưa phiếu đã chọn sang công cụ định giá. **Công cụ cân & chốt** hỗ trợ trừ bì tùy chọn, tra Barem Kett II, tạo phiếu ký gửi, chốt giá ảo để xem trước (không trừ tồn) hoặc chốt giá thật có xác nhận và khấu trừ tồn kho/khoản ứng. Hiện các giao dịch chỉ tồn tại trong bộ nhớ phiên app, chưa lưu sau khi đóng ứng dụng hoặc kết nối REST API.

## Backend

Backend Spring Boot nằm trong `backend`. API được định nghĩa dưới `/api`. Profile `dev` hiện dùng PostgreSQL cấu hình trong `application-dev.yml`; môi trường này cần migration phù hợp với schema hiện có trước khi bật Hibernate `ddl-auto: update`.
