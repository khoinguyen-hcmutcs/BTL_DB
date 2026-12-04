class MemoryStore {
  constructor() { this.values = new Map(); }
  getItem(key) { return this.values.get(key) ?? null; }
  setItem(key, value) { this.values.set(key, String(value)); }
  removeItem(key) { this.values.delete(key); }
}
globalThis.localStorage = new MemoryStore();
globalThis.sessionStorage = new MemoryStore();
const { api } = await import('./js/api.js');
const assert = (condition, detail) => { if (!condition) throw new Error(detail); };
const shouldFail = async (promise, expected) => {
  try { await promise; } catch (error) { assert(error.message.includes(expected), error.message); return; }
  throw new Error(`Phải có lỗi: ${expected}`);
};
await shouldFail(api.auth.login({employee_id:1, password:'wrong123'}),'không đúng');
await api.auth.login({employee_id:1, password:'demo123'});
assert((await api.auth.me()).user_id===1,'đăng nhập');
let group = await api.groups.create({name:'Nhóm kiểm thử'});
assert((await api.groups.list()).some(g=>g.id===group.id),'tạo nhóm');
let item = await api.menu.create({name:'Món kiểm thử',price:42000,status:'DANG_BAN',group_ids:[group.id]});
assert(item.id > 10, 'tạo món');
await api.menu.update(item.id,{name:'Món kiểm thử sửa',price:43000,status:'DANG_BAN',group_ids:[group.id]});
await shouldFail(api.groups.remove(group.id),'còn chứa món');
await api.menu.remove(item.id);
await api.groups.remove(group.id);
let area = await api.areas.create({name:'Khu kiểm thử', manager_id:1});
let table = await api.tables.create({name:'Bàn thử', area_id:area.id});
await shouldFail(api.areas.remove(area.id),'còn bàn');
let order = await api.orders.create({shift_id:1,table_ids:[table.id],items:[{menu_item_id:1,quantity:2}],note:'Thử đơn'});
assert(order.items[0].unit_price===55000,'giá đơn ban đầu');
await shouldFail(api.orders.create({shift_id:1,table_ids:[table.id],items:[{menu_item_id:1,quantity:1}]}),'đang phục vụ');
await shouldFail(api.tables.remove(table.id),'đã gắn với đơn hàng');
await api.menu.update(1,{name:'Phở bò tái',price:60000,status:'DANG_BAN',group_ids:[1]});
order = await api.orders.update(order.id,{items:[{menu_item_id:1,quantity:3}],note:'Đã sửa'});
await shouldFail(api.orders.update(order.id,{items:[{menu_item_id:7,quantity:1}]}),'không thuộc đơn');
const freeTable=(await api.tables.list()).find(t=>t.status==='TRONG');
await shouldFail(api.orders.create({shift_id:1,table_ids:[freeTable.id],items:[{menu_item_id:9,quantity:1}]}),'món kèm');
assert(order.items[0].unit_price===55000,'giữ nguyên giá khi khách đặt');
assert((await api.tables.list()).find(t=>t.id===table.id).status==='DANG_PHUC_VU','bàn đang phục vụ');
assert((await api.orders.list()).length===6,'lưu đơn hàng');
await shouldFail(api.shifts.open({opening_cash:-1}),'không âm');
await shouldFail(api.shifts.open({opening_cash:100000}),'đã có ca đang mở');
await shouldFail(api.shifts.close(1),'đơn đang phục vụ');
const inv = await api.invoices.create({order_id:order.id});
assert(inv.total===55000*3,'tổng hóa đơn');
await shouldFail(api.invoices.create({order_id:order.id}),'đã có hóa đơn');
await shouldFail(api.invoices.pay(order.id,{method_id:1,amount:-1}),'không hợp lệ');
const pay = await api.invoices.pay(order.id,{method_id:2,amount:inv.total,note:'Mã GD 123'});
assert(pay.status==='THANH_CONG' && pay.note==='Mã GD 123' && !('cash_received' in pay),'thanh toán theo hợp đồng BE');
await shouldFail(api.invoices.pay(order.id,{method_id:1,amount:inv.total}),'đã thanh toán');
assert((await api.tables.list()).find(t=>t.id===table.id).status==='TRONG','bàn được giải phóng');
assert((await api.employees.list({role:'NHAN_VIEN'})).length===1,'lọc nhân viên');
await shouldFail(api.employees.create({last_name:'Trần',first_name:'Bình',password:'abc123',hired_at:'2026-11-01',phone_numbers:['1234567890123456'],role:'NHAN_VIEN'}),'điện thoại');
const emp = await api.employees.create({last_name:'Trần',first_name:'Bình',password:'abc123',hired_at:'2026-11-01',phone_numbers:['0987654321'],role:'NHAN_VIEN'});
await shouldFail(api.employees.remove(2),'tham chiếu');
await api.employees.remove(emp.id);
assert((await api.payments.list({from:'2000-01-01',to:'2999-12-31'})).length===4,'nhật ký thanh toán');
await shouldFail(api.payments.list({from:'2026-12-02',to:'2026-12-01'}),'Invalid date range');
const side = await api.menu.create({name:'Kim chi',price:5000,status:'DANG_BAN',group_ids:[3],is_side_dish:true,side_item_ids:[]});
await shouldFail(api.menu.create({name:'Món X',price:5000,status:'DANG_BAN',group_ids:[1],side_item_ids:[1]}),'món kèm');
await shouldFail(api.menu.create({name:'Món Y',price:1.5,status:'DANG_BAN',group_ids:[1]}),'số nguyên');
assert((await api.managers.list())[0].last_name==='Quản lý','danh sách quản lý');
await shouldFail(api.employees.create({last_name:'A',first_name:'B',password:'x',hired_at:'2026-01-01',role:'QUAN_LY'}),'cấp quản lý');
assert((await api.reports.shiftRevenue(2)).revenue===305000,'doanh thu ca');
assert((await api.reports.revenue({from:'2000-01-01',to:'2999-12-31'})).reduce((s,r)=>s+r.revenue,0)===529000,'doanh thu theo ngày');
await shouldFail(api.reports.revenue({from:'2026-12-02',to:'2026-12-01'}),'trước hoặc bằng');
assert((await api.shifts.approve(2)).approved_by===1,'duyệt ca');
await shouldFail(api.shifts.approve(2),'đã được duyệt');
await api.auth.logout();
await api.auth.login({employee_id:2, password:'nv123456'});
assert((await api.auth.me()).role==='NHAN_VIEN','vai trò nhân viên');
await shouldFail(api.shifts.approve(2),'quyền');
await shouldFail(api.reports.revenue({from:'2026-01-01',to:'2026-12-31'}),'quyền');
const mine = await api.shifts.open({opening_cash:100000});
assert(mine.employee_id===2,'nhân viên mở ca');
await api.shifts.close(mine.id);
await api.auth.logout();
await shouldFail(api.auth.me(),'đăng nhập');
console.log('PASS: login/role, CRUD món/nhóm/khu/bàn, đơn hàng, ca, hóa đơn & thanh toán, nhân viên, báo cáo, logout');
