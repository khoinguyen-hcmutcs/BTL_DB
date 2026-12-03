# Frontend – các trang 1 đến 5

Phần FE gồm đăng nhập, quản lý món ăn, nhóm món, khu vực và bàn, đơn hàng. Công nghệ: Vue 3, Vite, Bootstrap 5, JavaScript, Vue Router, Fetch API.

## Chạy với Backend

Từ thư mục gốc repository, cài Python dependencies theo README gốc. Nếu backend chưa thiết lập SECRET_KEY, có thể khởi động Flask cho môi trường phát triển bằng lệnh sau (chỉ cấu hình session trong tiến trình, không sửa file src):

```bash
python -c "import sys,secrets; sys.path.insert(0,'src'); from server import app; app.secret_key=secrets.token_hex(32); app.run(host='127.0.0.1',port=5000)"
```

Mở terminal khác tại thư mục gốc, cài Node.js (khuyến nghị Node 22), sau đó:

```bash
cd static
npm install
npm run dev
```

Mở `http://localhost:5173` hoặc địa chỉ Vite hiển thị. Frontend gọi `/api/...` cùng origin; Vite proxy chuyển tiếp tới `http://127.0.0.1:5000`. Session cookie được trình duyệt gửi tự động. Đăng nhập bằng mã nhân viên và mật khẩu theo backend.

## Luồng sử dụng

- Quản lý vào trang món ăn sau khi đăng nhập; nhân viên vào Sơ đồ bàn.
- Chọn một hoặc nhiều bàn trống để tạo đơn. Bấm bàn đang phục vụ để sửa ghi chú và số lượng món hiện có của đơn.
- Chọn nhóm món, tìm món và điều chỉnh giỏ hàng. Lưu đơn xong quay về Sơ đồ bàn.
- Quản lý có thêm trang nhóm món, khu vực và bàn.

API contract sử dụng các tài liệu trong `docs/api_docs/` của repository và controller tương ứng.

## Điều hướng giữa các phân hệ

Đăng ký route `shifts` cho quản lý ca và `payment` cho lập hóa đơn, thanh toán trong `js/app.js`. Khi chuyển sang `payment`, FE truyền `order_id` qua query (`route.query.order_id`). Sau khi thay đổi ca hoặc thanh toán, gọi `reloadData()` trong `js/state.js` trước khi quay về Sơ đồ bàn. Nút điều hướng chỉ hiển thị khi route tương ứng tồn tại.

## Build và phục vụ bằng Flask

Tại `static/`, chạy `npm run build` để tạo `static/dist/`. Từ thư mục gốc repository, có thể phục vụ bản build tại `http://127.0.0.1:5000/static/index.html` bằng cách cấu hình đường dẫn static và session trong tiến trình Flask mà không sửa `src/`:

```bash
python -c "import sys,secrets; from pathlib import Path; sys.path.insert(0,'src'); from server import app; app.static_folder=str(Path('static/dist').resolve()); app.secret_key=secrets.token_hex(32); app.run(host='127.0.0.1',port=5000)"
```
