# Restaurant POS – Phân hệ đăng nhập, danh mục và đơn hàng

Phần mã nguồn này triển khai một phần giao diện frontend của dự án Restaurant POS, bao gồm đăng nhập, quản lý món ăn, nhóm món, khu vực và bàn, sơ đồ bàn và quản lý đơn hàng.

Công nghệ sử dụng: Vue 3, Vite, Bootstrap 5, JavaScript, Vue Router và Fetch API.

## Chức năng

- Đăng nhập, đăng xuất và điều hướng theo vai trò nhân viên hoặc quản lý.
- Quản lý món ăn và nhóm món.
- Quản lý khu vực và bàn.
- Hiển thị sơ đồ bàn theo khu vực và trạng thái bàn.
- Chọn một hoặc nhiều bàn để tạo đơn, tìm kiếm món ăn, lọc theo nhóm món và điều chỉnh giỏ hàng.
- Xem danh sách đơn hàng, cập nhật ghi chú và số lượng món hiện có trong đơn.

## Chạy trong môi trường phát triển

Tại thư mục gốc của repository, cài đặt các thư viện Python và khởi động backend:

```bash
pip install -r requirements.txt
python -c "import sys,secrets; sys.path.insert(0,'src'); from server import app; app.secret_key=secrets.token_hex(32); app.run(host='127.0.0.1',port=5000)"
```

Cài đặt Node.js (khuyến nghị phiên bản 22), sau đó mở terminal khác tại thư mục gốc của repository:

```bash
cd static
npm install
npm run dev
```

Truy cập `http://localhost:5173` hoặc địa chỉ được Vite hiển thị trong terminal. Đăng nhập bằng mã nhân viên và mật khẩu.

## Kết nối API

Frontend gửi request đến `/api/...`. Vite proxy chuyển tiếp các request đến backend Flask tại `http://127.0.0.1:5000`. Phiên đăng nhập được duy trì bằng session cookie.

Cấu hình proxy nằm trong `vite.config.js`. Các hàm gọi API được tổ chức trong `js/api.js` dựa trên tài liệu API tại `docs/api_docs/` của repository và các controller tương ứng.

## Tích hợp với các phân hệ frontend khác

Các điểm tích hợp được quy ước trong `js/app.js` và `js/state.js`:

- Route `shifts` dành cho phân hệ quản lý ca làm việc.
- Route `payment` dành cho phân hệ lập hóa đơn và thanh toán, nhận mã đơn hàng qua `route.query.order_id`.
- Hàm `reloadData()` trong `js/state.js` dùng để tải lại dữ liệu sau khi thay đổi ca hoặc thanh toán, trước khi quay về sơ đồ bàn.

Các nút điều hướng đến những phân hệ này chỉ hiển thị khi route tương ứng được đăng ký.

## Build

Tại thư mục `static/`, chạy:

```bash
npm run build
```

Kết quả build nằm trong `static/dist/`. Để phục vụ bản build bằng Flask trong môi trường phát triển, chạy lệnh sau tại thư mục gốc repository:

```bash
python -c "import sys,secrets; from pathlib import Path; sys.path.insert(0,'src'); from server import app; app.static_folder=str(Path('static/dist').resolve()); app.secret_key=secrets.token_hex(32); app.run(host='127.0.0.1',port=5000)"
```

Truy cập `http://127.0.0.1:5000/static/index.html`.
