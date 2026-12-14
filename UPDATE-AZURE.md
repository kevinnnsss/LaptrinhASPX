# Cập nhật KevLouis Watch

1. Ứng dụng tự chạy UpgradeWatch.sql khi tải đánh giá lần đầu. Nếu tài khoản ứng dụng thiếu quyền tạo bảng, hãy chạy thủ công như sau. Trong Azure SQL, mở đúng database mà App Service dùng (WatchStoreConnectionString). Sao lưu dữ liệu trước khi triển khai. Chạy toàn bộ UpgradeWatch.sql một lần bằng Query editor hoặc SSMS. Script có thể chạy lại, chỉ tạo WatchReviews và WatchRecovery nếu chưa có. Không chạy lại script khởi tạo Database_layout.sql. Tài khoản ứng dụng cần quyền đọc và ghi hai bảng mới.
2. Trong App Service kevlouis-watch, vào Environment variables → App settings và thêm các biến bên dưới. Lưu thay đổi. Dùng tài khoản gửi thư được phép gửi SMTP qua STARTTLS cổng 587 với tên đăng nhập là địa chỉ email. Nếu nhà cung cấp yêu cầu OAuth thì cần thay bộ gửi SMTP hiện tại.
   - WATCH_SITE_URL = URL HTTPS gốc thực tế của website, kết thúc bằng dấu /
   - WATCH_SMTP_HOST = máy chủ SMTP
   - WATCH_SMTP_USER = địa chỉ email gửi
   - WATCH_SMTP_PASSWORD = mật khẩu ứng dụng hoặc thông tin xác thực SMTP do nhà cung cấp cấp
   Không đưa mật khẩu vào GitHub, Web.config hay ảnh chụp màn hình. Khi thử cục bộ, đặt cùng tên biến trong môi trường chạy IIS Express và dùng URL HTTPS cục bộ.
3. Từ thư mục có BCBTL.sln, kiểm tra thay đổi rồi chạy trong PowerShell nếu đang ở nhánh main.

```powershell
git status -sb
git add -- BCBTL/BCBTL.csproj BCBTL/Login.aspx BCBTL/Site.Master BCBTL/Site.Master.cs BCBTL/ProductDetail.aspx BCBTL/ProductList.aspx BCBTL/Compare.aspx BCBTL/Customer.css BCBTL/Helpers/CustomerTools.cs BCBTL/MyOrders.aspx BCBTL/Recovery.aspx BCBTL/Reviews.ascx UpgradeWatch.sql UPDATE-AZURE.md
git diff --cached --stat
git commit -m "Add order history, watch comparison, reviews and email recovery"
git push origin main
```

4. Mở GitHub → Actions và kiểm tra cả build và deploy của commit mới. Workflow đóng gói SQL vào BCBTL.dll. Không cần tạo App Service khác.
5. Kiểm tra trên website sau triển khai.
   - Đăng nhập bằng khách hàng đã mua hàng, mở Đơn của tôi. Đơn khi chưa đăng nhập không gắn với tài khoản.
   - Bấm So sánh từ trang chi tiết, chọn thêm hai mẫu và thử bỏ một mẫu.
   - Viết đánh giá rồi sửa, tải lại để kiểm tra chỉ còn một đánh giá của tài khoản trên sản phẩm đó.
   - Dùng Quên mật khẩu với tài khoản khách hàng có email thật. Kiểm tra thư, đặt mật khẩu mới rồi đăng nhập. Liên kết dùng một lần trong 15 phút, mỗi tài khoản chờ 2 phút trước lần gửi tiếp. Thông báo gửi chung không xác nhận thư đã đến. Nếu không nhận được, kiểm tra nhật ký SMTP và cấu hình gửi thư.

