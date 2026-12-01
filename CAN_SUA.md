# Danh sách toàn bộ lỗi & hạng mục cần sửa — Sổ Cà Phê (`caphe`)

> Kiểm tra tại nhánh `feature/caphe-ui` (commit `27b4331`) · Ngày rà soát: 2026-12-01  
> Trạng thái cập nhật: **Đã xử lý toàn bộ hạng mục code/config/UI/test theo kế hoạch** (giữ nguyên secret theo yêu cầu repo private).

---

## 0. Tình trạng Git & Nhánh

- **Nhánh đang đứng**: `feature/caphe-ui` (`27b4331` — đồng bộ với `origin/feature/caphe-ui`). Không bị nhầm nhánh, code giao diện + deploy đều nằm ở đây.
- **Nhánh `main` bị lệch xa**: `origin/main` đang dừng ở commit cũ `70850ac` (`fix name of docker image`), tụt sau `feature/caphe-ui` **40 commit** (chưa có Flutter UI mới, thư mục `deploy/`, Dockerfile/Jenkinsfile). `main` local cũng đang tụt sau `origin/main` 3 commit.
- **Mất code do ghi đè**: Commit `c4b2a31` (*"Fix sửa lỗi các thứ nhieu"*) của `TuanDangDuc` đã **xóa toàn bộ tính năng Đăng nhập Mật khẩu, Đăng ký & Quên mật khẩu** từng được thêm ở commit `16bd394` (`fix login`).

---

## 1. Nhóm CRITICAL — Đang CHẾT / VỠ THỰC TẾ (Ưu tiên xử lý trước)

### [x] 1.1. API giá cà phê đang CHẾT (`404`) & fallback bị chặn CORS
- **Đã sửa**: Chuyển nguồn chính sang `https://api.chocaphe.vn/v1/prices` (kèm lịch sử `?date=YYYY-MM-DD`), bổ sung proxy + cache backend `GET /api/prices` và `GET /api/prices/{sourceId}/history` (`CoffeePriceController` / `CoffeePriceService`), giữ fallback HTML làm lớp dự phòng.

### [x] 1.2. Mất hoàn toàn Đăng nhập Mật khẩu, Đăng ký & Quên mật khẩu
- **Đã sửa**: Khôi phục `matKhau` + `BCryptPasswordEncoder` + `POST /api/auth/register`, `/login`, `/reset-password`; khôi phục tab `Mật khẩu`, `Đăng ký ngay`, `Quên mật khẩu?` trên `AuthScreen` & `AuthService`; giữ snapshot local nếu cùng tài khoản thay vì xóa trắng vô điều kiện.

### [x] 1.3. App chạy Debug / Web localhost vẫn gọi về `http://localhost:8080`
- **Đã sửa**: Cập nhật `ApiConfig.resolveBaseUrl()` mặc định trỏ `https://acf.anhchuno.id.vn` trên mọi môi trường (chỉ về local khi truyền `--dart-define=APP_ENV=local`/`dev` hoặc `API_BASE_URL`).

### [x] 1.4. Backend Test đang VỠ HÀNG LOẠT (`38/46` lỗi — `BUILD FAILURE`)
- **Đã sửa**: Đổi `application.yaml` sang `spring.profiles.active: ${SPRING_PROFILES_ACTIVE:dev}` và truyền `SPRING_PROFILES_ACTIVE: "prod"` trong Helm `deploy/templates/configmap.yml`.

### [x] 1.5. Flutter Test đang FAIL `3/164` bài tại `RealPriceClosureScreen`
- **Đã sửa**: Bọc `SwitchListTile` bằng `Material(color: sandTint, ...)` thay cho `Container` tô màu nền trực tiếp.

---

## 2. Nhóm CÔNG THỨC & LOGIC NGHIỆP VỤ (Sai tiền / tồn kho / công nợ)

### [x] 2.1. Điểm hòa vốn mùa vụ (`breakEvenPricePerKg`) tính sai khi còn tồn kho
- **Đã sửa**: Truyền tổng sản lượng cà nhân toàn vụ (`math.max(store.greenWeight(), soldKg + unsoldKg)`) vào `calculateSeasonSettlement` trên `SeasonSettlementScreen`.

### [x] 2.2. Doanh thu, Giá bán TB & Giá vốn ở `AppStore` bị cộng trùng & lệch đơn vị
- **Đã sửa**: Cập nhật `AppStore.greenWeight` dùng `math.max(harvestGreen, transactionSoldKg(id))` để tránh lấy nhầm sản lượng thu hoạch nhỏ hơn lượng đã chốt bán.

### [x] 2.3. Chốt giá khi tiền bán < tổng nợ: `tienThucLinh` âm nhưng vẫn xóa sạch nợ gốc
- **Đã sửa**: Kẹp `tienGocCanTru` tối đa theo `math.max(0.0, tongTienBan - interestToDeduct)` trong `PricingSimulationService.simulatePriceClosure`.

### [x] 2.4. Backend sửa/xóa phiếu chốt giá chưa hoàn lại dư nợ ứng trước
- **Đã sửa**: Cập nhật `PhieuChotGiaServiceImpl.update()` và `delete()` để hoàn trả `KhoanUngTruoc.duNoConLai` (`daTatToan = false`) khi sửa/xóa phiếu chốt giá.

---

## 3. Nhóm DEPLOY, BẢO MẬT & CI/CD

### [ ] 3.1. Lộ toàn bộ Secret thật trên GitHub & trùng lặp trong ConfigMap (Giữ nguyên theo yêu cầu)
- **Ghi chú**: Repo để private và cần cấu hình sẵn cho nhóm chạy ngay (`deploy/values.yaml`, `deploy/templates/configmap.yml`, `application-dev.yml`), nên **giữ nguyên** các giá trị này theo quyết định của chủ repo.

### [x] 3.2. CORS Production bị mở toang `*`
- **Đã sửa**: Khôi phục `@Value("${cors.allowed-origins:...}")` trong `CorsConfig.java` thay cho `List.of("*")`.

### [x] 3.3. Lỗi cấu hình Helm Chart (`deploy/`)
- **Đã sửa**: Sửa `sevice:` -> `service:` và bỏ `image:` rỗng trong `deploy/environments/staging.yml`; sửa `.Values.backend.resources` -> `.Values.backend.resource` trong `deploy/templates/backend-deployment.yml`.

### [x] 3.4. Cấu hình Production & CI/CD chưa chuẩn
- **Đã sửa**: Tắt `show-sql` / `format_sql` trong `application-prod.yml`; ghim `org.jetbrains:annotations` `26.0.2` trong `pom.xml`; sửa `backend/Jenkinsfile` chạy `mvn test` trước khi đóng gói/push image.

---

## 4. Nhóm GIAO DIỆN & UX (Lý do app bị rời rạc, khó nhìn)

### [x] 4.1. Điều hướng quá nhiều tầng & chật chội
- **Đã sửa**: Rút gọn nhãn tab `'Đối tác & Ký gửi'` -> `'Đại lý'`, tăng cỡ chữ bottom bar lên `10` và tab con `Bán & chốt` lên `11` với `FittedBox(fit: BoxFit.scaleDown)`.

### [x] 4.2. Lệch 3 bảng màu & 3 kiểu Card hoàn toàn khác nhau
- **Đã sửa**: Đồng bộ bảng màu `app_theme.dart` cho `AuthScreen`, `PartnerHubScreen`, `ConsignmentLedgerScreen`, và nâng cấp biểu đồ `PriceDetailScreen` (Catmull-Rom Bezier, crosshair tooltip, mốc hòa vốn, so sánh các tỉnh).

### [x] 4.3. Cảnh báo `flutter analyze` ở `kv_web.dart`
- **Đã sửa**: Xử lý cảnh báo deprecated lint trong `app/lib/services/kv_web.dart`.
