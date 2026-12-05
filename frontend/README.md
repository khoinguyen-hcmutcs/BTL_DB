# Frontend (bản gộp của `frontend/` và `static/`)

Bản này là **bản FE duy nhất**, gộp từ hai thư mục FE trước đó. Các điểm lấy từ bản `static/`: khi sửa đơn chỉ hiện bàn của đơn đó, `PATCH` đơn chỉ gửi các dòng đổi số lượng, nút giảm bị khóa ở số lượng 1, tên món đã xóa hiện `Món #id`, đường dẫn tương đối trong `index.html`. Các phần còn lại của `static/` đã có sẵn trong bản này. Sau khi cả nhóm đồng ý, có thể xóa thư mục `static/` cũ.

## Việc còn lại phía FE

- Chạy `npm install`, `npm run dev`, `npm run build` và bấm qua các màn để kiểm chứng trên trình duyệt (chưa làm được trong môi trường soạn).
- Khi BE chốt giá trị trạng thái (món ngừng bán, đơn và hóa đơn đã thanh toán, trạng thái bàn khác `TRONG`), chỉnh các hằng số trong `Workspace.vue` và `InvoicesPage.vue`.
- Khi BE có endpoint cho thủ tục hoặc hàm thống kê (yêu cầu 3.3 của đề), thêm màn tương ứng vào `ReportsPage.vue`.
- Sắp xếp món: hiện chỉ gửi `sort=name`, các kiểu khác xử lý ở FE, chờ BE chốt danh sách giá trị.
- Realtime (polling 5 giây hoặc SSE) cho sơ đồ bàn: tùy chọn.

Phần FE gồm đăng nhập, quản lý món ăn, nhóm món, khu vực và bàn, đơn hàng.

Công nghệ: Vue 3, Vite, Bootstrap 5, JavaScript, Vue Router, Fetch API.

## Chạy Frontend

Cài Node.js (khuyến nghị Node 22), sau đó mở terminal ở thư mục gốc project:

```bash
cd frontend
npm install
npm run dev
```

Mở `http://localhost:5173` (hoặc địa chỉ Vite hiện trong terminal).

Tài khoản quản lý demo: `demo`, mật khẩu `demo123`. Tài khoản này dùng được cả chức năng quản lý và bán hàng.

Khi `MODE` là `"demo"`, dữ liệu được lưu trong `localStorage` và thông tin đăng nhập được lưu trong `sessionStorage`.

## Luồng sử dụng

- Quản lý vào trang món ăn sau khi đăng nhập; nhân viên vào Sơ đồ bàn.
- Từ Sơ đồ bàn, chọn một hoặc nhiều bàn trống rồi tạo đơn. Bấm bàn đang phục vụ để sửa đơn cũ.
- Chọn nhóm món, tìm món và điều chỉnh giỏ hàng. Lưu đơn xong quay về Sơ đồ bàn.
- Quản lý có thêm trang nhóm món, khu vực và bàn.

## Nối với Backend (theo BE trong repo, thư mục `docs/api_docs`)

Nguồn chuẩn của hợp đồng API là các controller và `docs/api_docs` của Backend. FE đã được chỉnh theo đó.

1. Chạy MySQL: `docker compose up -d` ở thư mục gốc repo.
2. Chạy Flask (ở thư mục gốc repo, đã cài `requirements.txt`): `cd src && python server.py` (cổng 5000).
3. Chạy FE nối Backend: `cd frontend && npm run dev:api`. Vite proxy `/api` sang `http://localhost:5000` nên cùng origin, cookie phiên hoạt động và Backend không cần CORS.
4. `npm run dev` vẫn chạy chế độ demo (dữ liệu giả, không cần Backend).

Điểm FE đã theo đúng BE:

- Đăng nhập bằng `employee_id` (số) và `password`. Response `employee_id, last_name, first_name, role`; vai trò lấy trực tiếp từ `role`.
- Tạo đơn chỉ gửi `shift_id, table_ids, note, items[{menu_item_id, quantity}]` (đơn giá do BE chốt). Sửa đơn (`PATCH`) chỉ gửi `note` và số lượng các dòng đã có, nên giao diện sửa đơn không cho thêm món, đổi bàn hay xóa dòng.
- Món kèm: `is_side_dish`, `side_item_ids`. Thực đơn gọi món chỉ hiện món chính; chọn món chính xong mới hiện món kèm được gắn. Món kèm không đi cùng món chính thì BE trả 400, FE tự bỏ khỏi giỏ.
- `PATCH` món ăn, khu vực, bàn gửi đủ các trường như body tạo. Trạng thái bàn do hệ thống suy ra, FE không gửi.
- Thanh toán gửi `method_id, amount, note`. BE không có tiền khách đưa/tiền thừa nên ô này chỉ để tính tiền thừa trên giao diện.
- Nhân viên: `management_level` là chuỗi, bắt buộc với quản lý và chỉ dành cho quản lý. BE chưa có API đổi mật khẩu nên màn sửa không có ô mật khẩu.
- Báo cáo chỉ có doanh thu theo ngày, theo ca và nhật ký thanh toán, vì BE không có báo cáo nhóm món.
- Sắp xếp món: FE chỉ gửi `sort=name` (BE ghi `e.g. name`), các kiểu sắp xếp giá được xử lý ở FE.

## Điều hướng giữa các phân hệ

Sau khi lưu đơn có thể sang `/payment?order_id=` để lập hóa đơn và thanh toán. Sau khi đổi ca hoặc thanh toán, FE gọi `reloadData()` trong `js/state.js` để làm mới dữ liệu.

## Build

```bash
npm run build
```

File build nằm trong `frontend/dist/`.

## Các phân hệ đã hoàn thiện

| Route | Chức năng | Vai trò |
|---|---|---|
| `/shifts` | Mở ca, đóng ca, duyệt ca, doanh thu từng ca | Nhân viên, quản lý (duyệt ca: quản lý) |
| `/invoices` | Đơn chờ lập hóa đơn, danh sách và lọc hóa đơn | Nhân viên, quản lý |
| `/payment?order_id=` | Lập hóa đơn, thanh toán một phương thức, tiền thừa, biên nhận | Nhân viên, quản lý |
| `/employees` | CRUD, tìm kiếm, lọc nhân viên | Quản lý |
| `/reports` | Doanh thu theo ngày, theo ca, nhật ký thanh toán | Quản lý |

Tài khoản demo: mã nhân viên `1` / `demo123` (quản lý) và `2` / `nv123456` (nhân viên).

Các màn mới dùng chung `Layout.vue` và `nav.js`, gọi API qua `api.js`, báo lỗi bằng `fail()` trong `state.js` (401 thì về trang đăng nhập).

## Việc Backend cần hoàn thiện để chạy thật

Các controller trong BE hiện chỉ kiểm tra dữ liệu đầu vào rồi trả dữ liệu mẫu cố định, các `get_services()` còn là TODO. FE đã đúng hợp đồng nhưng chỉ chạy thật khi BE làm xong các điểm sau:

1. Đặt `app.config["SECRET_KEY"]` trong `server.py` (đang bị comment). Thiếu thì `session["user_id"]` làm `POST /api/auth/login` lỗi 500.
2. Viết các service: kiểm tra mật khẩu băm ở login (hiện luôn trả người dùng mẫu), phân quyền `403` cho thao tác của quản lý, các lỗi `404`/`409` như ghi trong TODO.
3. Giá trị trạng thái chưa chốt trong tài liệu: món `NGUNG_BAN` (FE đang dùng), hóa đơn đã thanh toán (demo dùng `DA_THANH_TOAN`), đơn đã thanh toán (`HOAN_TAT`), trạng thái bàn ngoài `TRONG` (FE coi mọi giá trị khác `TRONG` là đang phục vụ).
4. `sort` của `GET /api/menu-items`: BE chưa chốt danh sách giá trị.
5. Chạy BE bằng `cd src && python server.py` (các import dùng đường dẫn tính từ thư mục `src`).
