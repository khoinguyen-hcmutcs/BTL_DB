import { MODE, API_BASE_URL } from "./config.js";

const DB_KEY = "restaurant_pos_frontend_demo_v1";
const SESSION_KEY = "restaurant_pos_frontend_demo_session";

export class ApiError extends Error {
  constructor(message, status = 400) {
    super(message);
    this.name = "ApiError";
    this.status = status;
  }
}

const ago = (d, h = 9) => { const t = new Date(); t.setDate(t.getDate() - d); t.setHours(h, 0, 0, 0); return t.toISOString(); };

const rawData = () => ({
  groups: [
    { id: 1, name: "Món chính" },
    { id: 2, name: "Đồ uống" },
    { id: 3, name: "Món ăn kèm" },
    { id: 4, name: "Tráng miệng" },
  ],
  menu: [
    { id: 1, name: "Phở bò tái", price: 55000, status: "DANG_BAN", group_ids: [1], side_item_ids: [8, 9] },
    { id: 2, name: "Cơm gà xối mỡ", price: 59000, status: "DANG_BAN", group_ids: [1] },
    { id: 3, name: "Bún bò Huế", price: 60000, status: "DANG_BAN", group_ids: [1], side_item_ids: [9] },
    { id: 4, name: "Bò lúc lắc", price: 95000, status: "DANG_BAN", group_ids: [1], side_item_ids: [8] },
    { id: 5, name: "Trà đào cam sả", price: 35000, status: "DANG_BAN", group_ids: [2] },
    { id: 6, name: "Cà phê sữa", price: 29000, status: "DANG_BAN", group_ids: [2] },
    { id: 7, name: "Nước suối", price: 15000, status: "DANG_BAN", group_ids: [2] },
    { id: 8, name: "Khoai tây chiên", price: 32000, status: "DANG_BAN", group_ids: [3], is_side_dish: true },
    { id: 9, name: "Trứng ốp la", price: 12000, status: "DANG_BAN", group_ids: [3, 1], is_side_dish: true },
    { id: 10, name: "Bánh flan", price: 25000, status: "NGUNG_BAN", group_ids: [4] },
  ],
  areas: [
    { id: 1, name: "Tầng trệt", manager_id: 1 },
    { id: 2, name: "Lầu 1", manager_id: 1 },
    { id: 3, name: "Sân vườn", manager_id: 1 },
  ],
  tables: [
    { id: 1, name: "Bàn 01", area_id: 1, status: "DANG_PHUC_VU" },
    { id: 2, name: "Bàn 02", area_id: 1, status: "TRONG" },
    { id: 3, name: "Bàn 03", area_id: 1, status: "TRONG" },
    { id: 4, name: "Bàn 04", area_id: 1, status: "TRONG" },
    { id: 5, name: "Bàn 05", area_id: 2, status: "DANG_PHUC_VU" },
    { id: 6, name: "Bàn 06", area_id: 2, status: "TRONG" },
    { id: 7, name: "Bàn 07", area_id: 2, status: "TRONG" },
    { id: 8, name: "Bàn 08", area_id: 3, status: "TRONG" },
    { id: 9, name: "Bàn 09", area_id: 3, status: "TRONG" },
  ],
  shifts: [
    { id: 1, status: "DANG_MO", opened_at: new Date().toISOString(), closed_at: null, opening_cash: 200000, approved_by: null, employee_id: 1 },
    { id: 2, status: "DA_DONG", opened_at: ago(2, 8), closed_at: ago(2, 16), opening_cash: 300000, approved_by: null, employee_id: 2 },
  ],
  orders: [
    { id: 101, shift_id: 1, employee_id: 1, table_ids: [1], status: "DANG_PHUC_VU", note: "Ít hành", created_at: new Date().toISOString(), items: [{ menu_item_id: 1, quantity: 2, unit_price: 55000 }, { menu_item_id: 5, quantity: 2, unit_price: 35000 }] },
    { id: 102, shift_id: 1, employee_id: 1, table_ids: [5], status: "DANG_PHUC_VU", note: "", created_at: new Date().toISOString(), items: [{ menu_item_id: 4, quantity: 1, unit_price: 95000 }, { menu_item_id: 7, quantity: 1, unit_price: 15000 }] },
    { id: 98, shift_id: 2, employee_id: 2, table_ids: [2], status: "HOAN_TAT", note: "", created_at: ago(2, 11), items: [{ menu_item_id: 3, quantity: 2, unit_price: 60000 }, { menu_item_id: 6, quantity: 2, unit_price: 29000 }] },
    { id: 99, shift_id: 2, employee_id: 2, table_ids: [4], status: "HOAN_TAT", note: "", created_at: ago(2, 13), items: [{ menu_item_id: 4, quantity: 1, unit_price: 95000 }, { menu_item_id: 8, quantity: 1, unit_price: 32000 }] },
    { id: 100, shift_id: 1, employee_id: 1, table_ids: [3], status: "HOAN_TAT", note: "", created_at: new Date(Date.now() - 86400000).toISOString(), items: [{ menu_item_id: 2, quantity: 1, unit_price: 59000 }] },
  ],
  employees: [
    { id: 1, last_name: "Quản lý", first_name: "Demo", hired_at: "2025-01-10", phone_numbers: ["0901234567"], role: "QUAN_LY", management_level: "Chủ cửa hàng" },
    { id: 2, last_name: "Nguyễn Văn", first_name: "An", hired_at: "2026-01-10", phone_numbers: ["0912345678"], role: "NHAN_VIEN", management_level: null },
  ],
  paymentMethods: [{ id: 1, name: "Tiền mặt", is_online: false }, { id: 2, name: "Chuyển khoản", is_online: true }],
  invoices: [
    { order_id: 98, created_at: ago(2, 12), status: "DA_THANH_TOAN", total: 178000, payment_id: 1 },
    { order_id: 99, created_at: ago(2, 14), status: "DA_THANH_TOAN", total: 127000, payment_id: 2 },
    { order_id: 100, created_at: ago(1, 10), status: "DA_THANH_TOAN", total: 59000, payment_id: 3 },
  ],
  payments: [
    { id: 1, invoice_order_id: 98, method_id: 1, amount: 178000, status: "THANH_CONG", paid_at: ago(2, 12) },
    { id: 2, invoice_order_id: 99, method_id: 2, amount: 127000, status: "THANH_CONG", paid_at: ago(2, 14) },
    { id: 3, invoice_order_id: 100, method_id: 1, amount: 59000, status: "THANH_CONG", paid_at: ago(1, 10) },
  ],
});
const fillDefaults = d => {
  d.menu.forEach(m => { m.is_side_dish ??= false; m.side_item_ids ??= []; });
  d.areas.forEach(a => { a.is_virtual ??= false; });
  return d;
};
const startingData = () => fillDefaults(rawData());

const clone = (value) => structuredClone(value);
function db() {
  const saved = localStorage.getItem(DB_KEY);
  if (saved) {
    try { return migrate(JSON.parse(saved)); } catch {}
  }
  const initial = startingData();
  localStorage.setItem(DB_KEY, JSON.stringify(initial));
  return initial;
}
function migrate(data) {
  const fresh = startingData();
  ["employees", "paymentMethods", "invoices", "payments"].forEach(k => { data[k] ??= fresh[k]; });
  fillDefaults(data);
  data.employees.forEach(e => { if (typeof e.management_level === "number") e.management_level = "Chủ cửa hàng"; e.management_level ??= null; });
  data.payments.forEach(p => { delete p.cash_received; delete p.change; p.note ??= null; });
  data.shifts.forEach(x => { x.closed_at ??= null; x.opening_cash ??= 0; x.approved_by ??= null; });
  return data;
}
function store(data) { localStorage.setItem(DB_KEY, JSON.stringify(data)); }
function requireText(value, title) {
  if (typeof value !== "string" || !value.trim()) throw new ApiError(`${title} không được để trống`);
  return value.trim();
}
function requireId(id, title) {
  if (!Number.isInteger(Number(id)) || Number(id) <= 0) throw new ApiError(`${title} không hợp lệ`);
  return Number(id);
}
function nextId(items) { return Math.max(0, ...items.map(x => x.id)) + 1; }
function find(items, id, what) {
  const item = items.find(x => x.id === Number(id));
  if (!item) throw new ApiError(`${what} không tồn tại`, 404);
  return item;
}
function requireSession() {
  const value = sessionStorage.getItem(SESSION_KEY);
  if (!value) throw new ApiError("Bạn cần đăng nhập", 401);
  return JSON.parse(value);
}
function setTableStatuses(data) {
  const busy = new Set(data.orders.filter(o => o.status === "DANG_PHUC_VU").flatMap(o => o.table_ids));
  data.tables.forEach(t => { t.status = busy.has(t.id) ? "DANG_PHUC_VU" : "TRONG"; });
}
function validateMenu(data, body, exclude = 0) {
  const name = requireText(body.name, "Tên món");
  const price = Number(body.price);
  if (body.price === "" || body.price === null || !Number.isInteger(price) || price < 0) throw new ApiError("Giá món phải là số nguyên không âm");
  if (!["DANG_BAN", "NGUNG_BAN"].includes(body.status)) throw new ApiError("Trạng thái món không hợp lệ");
  const groups = [...new Set((body.group_ids || []).map(Number))];
  if (!groups.length) throw new ApiError("Phải chọn ít nhất một nhóm món");
  groups.forEach(id => find(data.groups, id, "Nhóm món"));
  if (data.menu.some(x => x.id !== exclude && x.name.toLowerCase() === name.toLowerCase())) throw new ApiError("Tên món đã tồn tại");
  const side = [...new Set((body.side_item_ids || []).map(Number))];
  side.forEach(id => {
    if (id === exclude) throw new ApiError("Một món không thể là món kèm của chính nó");
    if (!find(data.menu, id, "Món kèm").is_side_dish) throw new ApiError("Món kèm phải là món được đánh dấu món kèm");
  });
  return { name, price, status: body.status, group_ids: groups, is_side_dish: Boolean(body.is_side_dish), side_item_ids: side };
}
function validateOrder(data, body, orderId = 0) {
  const shift = find(data.shifts, body.shift_id, "Ca làm việc");
  if (shift.status !== "DANG_MO") throw new ApiError("Ca làm việc đã đóng", 409);
  if (!orderId && shift.employee_id !== requireSession().user_id) throw new ApiError("Ca không thuộc nhân viên đang đăng nhập", 403);
  const tables = [...new Set((body.table_ids || []).map(Number))];
  if (!tables.length) throw new ApiError("Chọn ít nhất một bàn");
  tables.forEach(id => {
    find(data.tables, id, "Bàn");
    if (data.orders.some(o => o.id !== orderId && o.status === "DANG_PHUC_VU" && o.table_ids.includes(id))) throw new ApiError(`Bàn ${id} đang phục vụ đơn khác`, 409);
  });
  const items = (body.items || []).map(item => {
    const product = find(data.menu, item.menu_item_id, "Món ăn");
    const savedItem = data.orders.find(o => o.id === orderId)?.items.find(i => i.menu_item_id === product.id);
    const quantity = Number(item.quantity);
    if (!Number.isInteger(quantity) || quantity < 1) throw new ApiError(`Số lượng ${product.name} phải lớn hơn 0`);
    if (product.status !== "DANG_BAN" && quantity > (savedItem?.quantity ?? 0)) throw new ApiError(`Món ${product.name} đang ngừng bán`, 409);
    return { menu_item_id: product.id, quantity, unit_price: savedItem?.unit_price ?? product.price };
  });
  if (!items.length) throw new ApiError("Đơn hàng phải có ít nhất một món");
  if (!orderId) items.forEach(line => {
    const product = find(data.menu, line.menu_item_id, "Món ăn");
    if (product.is_side_dish && !items.some(o => find(data.menu, o.menu_item_id, "Món ăn").side_item_ids.includes(product.id)))
      throw new ApiError(`Món kèm "${product.name}" phải đi cùng một món có gắn món kèm này`);
  });
  return { shift_id: shift.id, table_ids: tables, items, note: String(body.note || "").trim(), employee_id: data.orders.find(o => o.id === orderId)?.employee_id ?? requireSession().user_id };
}

const accounts = { 1: { password: "demo123" }, 2: { password: "nv123456" } };
const orderSum = o => o.items.reduce((sum, i) => sum + i.quantity * i.unit_price, 0);
const dayKey = iso => { const d = new Date(iso); return `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, "0")}-${String(d.getDate()).padStart(2, "0")}`; };
const validDate = v => /^\d{4}-\d{2}-\d{2}$/.test(v || "") && !Number.isNaN(Date.parse(v));
function requireManager() {
  const session = requireSession();
  if (session.role !== "QUAN_LY") throw new ApiError("Bạn không có quyền thực hiện thao tác này", 403);
  return session;
}
function invoiceOf(data, orderId) {
  const item = data.invoices.find(i => i.order_id === Number(orderId));
  if (!item) throw new ApiError("Hóa đơn không tồn tại", 404);
  return item;
}
function validateEmployee(body, current) {
  const out = { ...current };
  const text = (key, title) => { if (!current || key in body) out[key] = requireText(body[key], title); if (out[key].length > 50) throw new ApiError(`${title} tối đa 50 ký tự`); };
  text("last_name", "Họ"); text("first_name", "Tên");
  if (!current || "hired_at" in body) { if (!validDate(body.hired_at)) throw new ApiError("Ngày vào làm phải có dạng YYYY-MM-DD"); out.hired_at = body.hired_at; }
  if (!current || "role" in body) {
    out.role = body.role ?? "NHAN_VIEN";
    if (!["NHAN_VIEN", "QUAN_LY"].includes(out.role)) throw new ApiError("Vai trò phải là NHAN_VIEN hoặc QUAN_LY");
  }
  if (!current || "phone_numbers" in body) {
    const phones = (body.phone_numbers || []).map(x => String(x).trim());
    if (phones.some(x => !x || x.length > 15)) throw new ApiError("Mỗi số điện thoại không được để trống và tối đa 15 ký tự");
    if (new Set(phones).size !== phones.length) throw new ApiError("Số điện thoại không được trùng nhau");
    out.phone_numbers = phones;
  }
  if (!current || "password" in body) {
    if (typeof body.password !== "string" || !body.password || body.password.length > 128) throw new ApiError("Mật khẩu không được để trống và tối đa 128 ký tự");
  }
  if ("management_level" in body && body.management_level != null && body.management_level !== "") {
    if (out.role !== "QUAN_LY") throw new ApiError("management_level chỉ dành cho quản lý");
    out.management_level = String(body.management_level).trim().slice(0, 50);
  }
  if (out.role === "QUAN_LY" && !out.management_level) throw new ApiError("Quản lý cần có cấp quản lý (management_level)");
  if (out.role !== "QUAN_LY") out.management_level = null;
  return out;
}

async function live(method, path, body) {
  let response;
  try {
    response = await fetch(`${API_BASE_URL}${path}`, {
      method,
      credentials: "include",
      headers: { "Content-Type": "application/json", Accept: "application/json" },
      ...(body === undefined ? {} : { body: JSON.stringify(body) }),
    });
  } catch {
    throw new ApiError("Không kết nối được máy chủ.", 0);
  }
  let data = null;
  try { data = await response.json(); } catch {}
  if (!response.ok) throw new ApiError(data?.message || `Lỗi máy chủ (${response.status})`, response.status);
  return data;
}

const demo = {
  async login({ employee_id, password }) {
    const id = Number(employee_id);
    if (!Number.isInteger(id) || id < 1) throw new ApiError("employee_id must be a positive integer");
    requireText(password, "Mật khẩu");
    const acc = accounts[id];
    if (!acc || acc.password !== password) throw new ApiError("Mã nhân viên hoặc mật khẩu không đúng", 401);
    const emp = find(db().employees, id, "Nhân viên");
    const user = { employee_id: emp.id, user_id: emp.id, last_name: emp.last_name, first_name: emp.first_name, role: emp.role };
    sessionStorage.setItem(SESSION_KEY, JSON.stringify(user));
    return clone(user);
  },
  async me() { return clone(requireSession()); },
  async logout() { sessionStorage.removeItem(SESSION_KEY); return null; },
  async groups() { requireSession(); return clone(db().groups); },
  async createGroup(body) {
    requireSession(); const data = db(), name = requireText(body.name, "Tên nhóm");
    if (data.groups.some(x => x.name.toLowerCase() === name.toLowerCase())) throw new ApiError("Nhóm món đã tồn tại");
    const item = { id: nextId(data.groups), name }; data.groups.push(item); store(data); return clone(item);
  },
  async updateGroup(id, body) {
    requireSession(); const data = db(), item = find(data.groups, id, "Nhóm món"), name = requireText(body.name, "Tên nhóm");
    if (data.groups.some(x => x.id !== item.id && x.name.toLowerCase() === name.toLowerCase())) throw new ApiError("Tên nhóm đã tồn tại");
    item.name = name; store(data); return clone(item);
  },
  async deleteGroup(id) {
    requireSession(); const data = db(), item = find(data.groups, id, "Nhóm món");
    if (data.menu.some(x => x.group_ids.includes(item.id))) throw new ApiError("Nhóm còn chứa món, không thể xóa");
    data.groups = data.groups.filter(x => x.id !== item.id); store(data); return null;
  },
  async menu() { requireSession(); return clone(db().menu); },
  async createMenu(body) {
    requireSession(); const data = db(), payload = validateMenu(data, body);
    const item = { id: nextId(data.menu), ...payload }; data.menu.push(item); store(data); return clone(item);
  },
  async updateMenu(id, body) {
    requireSession(); const data = db(), item = find(data.menu, id, "Món ăn");
    Object.assign(item, validateMenu(data, body, item.id)); store(data); return clone(item);
  },
  async deleteMenu(id) {
    requireSession(); const data = db(), item = find(data.menu, id, "Món ăn");
    if (data.orders.some(o => o.items.some(x => x.menu_item_id === item.id))) throw new ApiError("Món đã nằm trong đơn hàng, không thể xóa", 409);
    data.menu = data.menu.filter(x => x.id !== item.id); store(data); return null;
  },
  async areas() { requireSession(); const d = db(); return clone(d.areas.map(a => ({ ...a, table_count: d.tables.filter(t => t.area_id === a.id).length }))); },
  async createArea(body) {
    requireSession(); const data = db(), name = requireText(body.name, "Tên khu vực");
    const manager_id = requireId(body.manager_id, "Mã quản lý");
    if (!data.employees.some(e => e.id === manager_id && e.role === "QUAN_LY")) throw new ApiError("manager_id phải là một người quản lý");
    if (data.areas.some(x => x.name.toLowerCase() === name.toLowerCase())) throw new ApiError("Tên khu vực đã tồn tại");
    const item = { id: nextId(data.areas), name, manager_id, is_virtual: Boolean(body.is_virtual) }; data.areas.push(item); store(data); return clone(item);
  },
  async updateArea(id, body) {
    requireSession(); const data = db(), item = find(data.areas, id, "Khu vực"), name = requireText(body.name, "Tên khu vực");
    const manager_id = requireId(body.manager_id, "Mã quản lý");
    if (!data.employees.some(e => e.id === manager_id && e.role === "QUAN_LY")) throw new ApiError("manager_id phải là một người quản lý");
    if (data.areas.some(x => x.id !== item.id && x.name.toLowerCase() === name.toLowerCase())) throw new ApiError("Tên khu vực đã tồn tại");
    Object.assign(item, { name, manager_id, is_virtual: Boolean(body.is_virtual) }); store(data); return clone(item);
  },
  async deleteArea(id) {
    requireSession(); const data = db(), item = find(data.areas, id, "Khu vực");
    if (data.tables.some(t => t.area_id === item.id)) throw new ApiError("Khu vực còn bàn, không thể xóa");
    data.areas = data.areas.filter(x => x.id !== item.id); store(data); return null;
  },
  async tables() { requireSession(); return clone(db().tables); },
  async createTable(body) {
    requireSession(); const data = db(), name = requireText(body.name, "Tên bàn"), area_id = requireId(body.area_id, "Khu vực");
    find(data.areas, area_id, "Khu vực");
    if (data.tables.some(t => t.area_id === area_id && t.name.toLowerCase() === name.toLowerCase())) throw new ApiError("Tên bàn đã có trong khu vực");
    const item = { id: nextId(data.tables), name, area_id, status: "TRONG" }; data.tables.push(item); store(data); return clone(item);
  },
  async updateTable(id, body) {
    requireSession(); const data = db(), item = find(data.tables, id, "Bàn"), name = requireText(body.name, "Tên bàn"), area_id = requireId(body.area_id, "Khu vực");
    find(data.areas, area_id, "Khu vực");
    if (data.tables.some(t => t.id !== item.id && t.area_id === area_id && t.name.toLowerCase() === name.toLowerCase())) throw new ApiError("Tên bàn đã có trong khu vực");
    Object.assign(item, { name, area_id }); store(data); return clone(item);
  },
  async deleteTable(id) {
    requireSession(); const data = db(), item = find(data.tables, id, "Bàn");
    if (data.orders.some(o => o.table_ids.includes(item.id))) throw new ApiError("Bàn đã gắn với đơn hàng, không thể xóa");
    data.tables = data.tables.filter(t => t.id !== item.id); store(data); return null;
  },
  async shifts(f = {}) { requireSession(); return clone(db().shifts.filter(x => !f.status || x.status === f.status)); },
  async orders() { requireSession(); return clone(db().orders.sort((a, b) => b.id - a.id)); },
  async createOrder(body) {
    requireSession(); const data = db(), payload = validateOrder(data, body);
    const item = { id: nextId(data.orders), status: "DANG_PHUC_VU", created_at: new Date().toISOString(), ...payload };
    data.orders.push(item); setTableStatuses(data); store(data); return clone(item);
  },
  async updateOrder(id, body) {
    requireSession(); const data = db(), item = find(data.orders, id, "Đơn hàng");
    if (!("note" in body) && !("items" in body)) throw new ApiError("Cần ít nhất ghi chú hoặc danh sách món");
    const changes = (body.items || []).map(l => {
      const line = item.items.find(i => i.menu_item_id === Number(l.menu_item_id));
      if (!line) throw new ApiError("Món không thuộc đơn hàng này");
      const quantity = Number(l.quantity);
      if (!Number.isInteger(quantity) || quantity < 1) throw new ApiError("Số lượng phải lớn hơn 0");
      return [line, quantity];
    });
    if (item.status !== "DANG_PHUC_VU" || data.shifts.find(x => x.id === item.shift_id)?.status !== "DANG_MO") throw new ApiError("Đơn không còn sửa được: đã thanh toán hoặc ca đã đóng", 409);
    changes.forEach(([line, quantity]) => { line.quantity = quantity; });
    if ("note" in body) item.note = String(body.note || "").trim();
    store(data); return clone(item);
  },
  async shift(id) { requireSession(); return clone(find(db().shifts, id, "Ca làm việc")); },
  async openShift(body) {
    const me = requireSession(), data = db(), cash = Number(body.opening_cash);
    if (body.opening_cash === "" || body.opening_cash == null || !Number.isFinite(cash) || cash < 0) throw new ApiError("Số tiền đầu ca phải là số không âm");
    if (data.shifts.some(x => x.employee_id === me.user_id && x.status === "DANG_MO")) throw new ApiError("Bạn đã có ca đang mở", 409);
    const item = { id: nextId(data.shifts), employee_id: me.user_id, opened_at: new Date().toISOString(), closed_at: null, opening_cash: cash, status: "DANG_MO", approved_by: null };
    data.shifts.push(item); store(data); return clone(item);
  },
  async closeShift(id) {
    const me = requireSession(), data = db(), item = find(data.shifts, id, "Ca làm việc");
    if (item.employee_id !== me.user_id) throw new ApiError("Chỉ người mở ca mới được đóng ca", 403);
    if (item.status !== "DANG_MO") throw new ApiError("Ca đã đóng", 409);
    if (data.orders.some(o => o.shift_id === item.id && o.status === "DANG_PHUC_VU")) throw new ApiError("Ca còn đơn đang phục vụ, hãy thanh toán trước khi đóng ca", 409);
    item.status = "DA_DONG"; item.closed_at = new Date().toISOString(); store(data);
    return { id: item.id, status: item.status, closed_at: item.closed_at, approved_by: item.approved_by };
  },
  async approveShift(id) {
    const me = requireManager(), data = db(), item = find(data.shifts, id, "Ca làm việc");
    if (item.status !== "DA_DONG" || item.approved_by) throw new ApiError("Ca chưa đóng hoặc đã được duyệt", 409);
    item.approved_by = me.user_id; store(data);
    return { id: item.id, status: item.status, closed_at: item.closed_at, approved_by: item.approved_by };
  },
  async methods() { requireSession(); return clone(db().paymentMethods); },
  async invoices(f = {}) { requireSession(); return clone(db().invoices.filter(i => !f.status || i.status === f.status).sort((a, b) => b.order_id - a.order_id)); },
  async createInvoice(body) {
    requireSession(); const data = db(), order = find(data.orders, body.order_id, "Đơn hàng");
    if (order.status !== "DANG_PHUC_VU") throw new ApiError("Đơn chưa đủ điều kiện lập hóa đơn", 409);
    if (data.invoices.some(i => i.order_id === order.id)) throw new ApiError("Đơn đã có hóa đơn", 409);
    const item = { order_id: order.id, created_at: new Date().toISOString(), status: "CHUA_THANH_TOAN", total: orderSum(order), payment_id: null };
    data.invoices.push(item); store(data); return clone(item);
  },
  async invoice(orderId) { requireSession(); return clone(invoiceOf(db(), orderId)); },
  async pay(orderId, body) {
    requireSession(); const data = db(), inv = invoiceOf(data, orderId), order = find(data.orders, orderId, "Đơn hàng");
    if (inv.status !== "CHUA_THANH_TOAN") throw new ApiError("Hóa đơn đã thanh toán", 409);
    if (data.shifts.find(x => x.id === order.shift_id)?.status !== "DANG_MO") throw new ApiError("Ca đã đóng, không thể nhận thanh toán", 409);
    const method = find(data.paymentMethods, body.method_id, "Phương thức thanh toán"), amount = Number(body.amount);
    if (!Number.isFinite(amount) || amount < 0) throw new ApiError("Số tiền thanh toán không hợp lệ");
    const payment = { id: nextId(data.payments), invoice_order_id: inv.order_id, method_id: method.id, amount, status: "THANH_CONG", paid_at: new Date().toISOString(), note: body.note ? String(body.note).trim().slice(0, 255) : null };
    data.payments.push(payment); Object.assign(inv, { status: "DA_THANH_TOAN", payment_id: payment.id });
    order.status = "HOAN_TAT"; setTableStatuses(data); store(data); return clone(payment);
  },
  async payment(id) { requireSession(); return clone(find(db().payments, id, "Giao dịch")); },
  async employees(f = {}) {
    requireManager(); const q = String(f.search || "").trim().toLocaleLowerCase("vi");
    return clone(db().employees.filter(e => (!f.role || e.role === f.role) && `${e.last_name} ${e.first_name}`.toLocaleLowerCase("vi").includes(q)));
  },
  async employee(id) { requireManager(); return clone(find(db().employees, id, "Nhân viên")); },
  async createEmployee(body) {
    requireManager(); const data = db(), item = { id: nextId(data.employees), ...validateEmployee(body) };
    data.employees.push(item); store(data); return clone(item);
  },
  async updateEmployee(id, body) {
    requireManager(); const data = db(), item = find(data.employees, id, "Nhân viên");
    Object.assign(item, validateEmployee(body, item)); store(data); return clone(item);
  },
  async deleteEmployee(id) {
    const me = requireManager(), data = db(), item = find(data.employees, id, "Nhân viên");
    if (item.id === me.user_id) throw new ApiError("Không thể xóa tài khoản đang đăng nhập", 409);
    if (data.orders.some(o => o.employee_id === item.id) || data.shifts.some(x => x.employee_id === item.id || x.approved_by === item.id) || data.areas.some(a => a.manager_id === item.id))
      throw new ApiError("Nhân viên đang được đơn hàng, ca hoặc khu vực tham chiếu nên chưa thể xóa", 409);
    data.employees = data.employees.filter(e => e.id !== item.id); store(data); return null;
  },
  async managers() { requireSession(); return db().employees.filter(e => e.role === "QUAN_LY").map(e => ({ id: e.id, last_name: e.last_name, first_name: e.first_name, management_level: e.management_level })); },
  async payments(f = {}) {
    requireSession();
    if (f.from && f.to && f.from > f.to) throw new ApiError("Invalid date range");
    return clone(db().payments.filter(p => { const d = dayKey(p.paid_at); return (!f.from || d >= f.from) && (!f.to || d <= f.to); }).sort((a, b) => b.id - a.id));
  },
  async shiftRevenue(id) {
    requireManager(); if (!id) throw new ApiError("Thiếu mã ca");
    const data = db(), shift = find(data.shifts, id, "Ca làm việc"), ids = new Set(data.orders.filter(o => o.shift_id === shift.id).map(o => o.id));
    return { shift_id: shift.id, revenue: data.payments.filter(p => p.status === "THANH_CONG" && ids.has(p.invoice_order_id)).reduce((sum, p) => sum + p.amount, 0) };
  },
  async revenue(f = {}) {
    requireManager();
    if (!validDate(f.from) || !validDate(f.to)) throw new ApiError("Hãy chọn khoảng ngày hợp lệ");
    if (f.from > f.to) throw new ApiError("Ngày bắt đầu phải trước hoặc bằng ngày kết thúc");
    const byDay = {};
    db().payments.filter(p => p.status === "THANH_CONG").forEach(p => { const d = dayKey(p.paid_at); if (d >= f.from && d <= f.to) byDay[d] = (byDay[d] || 0) + p.amount; });
    return Object.keys(byDay).sort().map(date => ({ date, revenue: byDay[date] }));
  },
};

const route = (path, method = "GET", body) => MODE === "demo" ? null : live(method, path, body);
function query(params) {
  const q = new URLSearchParams(Object.entries(params).filter(([, value]) => value !== null && value !== undefined && value !== ""));
  return q.size ? `?${q}` : "";
}

const normalizeUser = u => ({ ...u, user_id: u.employee_id ?? u.user_id, display_name: `${u.last_name} ${u.first_name}` });

export const api = {
  mode: MODE,
  auth: {
    login: async body => normalizeUser(MODE === "demo" ? await demo.login(body) : await route("/api/auth/login", "POST", { employee_id: Number(body.employee_id), password: body.password })),
    me: async () => normalizeUser(MODE === "demo" ? await demo.me() : await route("/api/auth/me")),
    logout: () => MODE === "demo" ? demo.logout() : route("/api/auth/logout", "POST"),
  },
  groups: {
    list: () => MODE === "demo" ? demo.groups() : route("/api/menu-groups"),
    create: body => MODE === "demo" ? demo.createGroup(body) : route("/api/menu-groups", "POST", body),
    update: (id, body) => MODE === "demo" ? demo.updateGroup(id, body) : route(`/api/menu-groups/${id}`, "PATCH", body),
    remove: id => MODE === "demo" ? demo.deleteGroup(id) : route(`/api/menu-groups/${id}`, "DELETE"),
  },
  menu: {
    list: (filters = {}) => MODE === "demo" ? demo.menu() : route(`/api/menu-items${query(filters)}`),
    create: body => MODE === "demo" ? demo.createMenu(body) : route("/api/menu-items", "POST", body),
    update: (id, body) => MODE === "demo" ? demo.updateMenu(id, body) : route(`/api/menu-items/${id}`, "PATCH", body),
    remove: id => MODE === "demo" ? demo.deleteMenu(id) : route(`/api/menu-items/${id}`, "DELETE"),
  },
  areas: {
    list: () => MODE === "demo" ? demo.areas() : route("/api/areas"),
    create: body => MODE === "demo" ? demo.createArea(body) : route("/api/areas", "POST", body),
    update: (id, body) => MODE === "demo" ? demo.updateArea(id, body) : route(`/api/areas/${id}`, "PATCH", body),
    remove: id => MODE === "demo" ? demo.deleteArea(id) : route(`/api/areas/${id}`, "DELETE"),
  },
  tables: {
    list: (filters = {}) => MODE === "demo" ? demo.tables() : route(`/api/tables${query(filters)}`),
    create: body => MODE === "demo" ? demo.createTable(body) : route("/api/tables", "POST", body),
    update: (id, body) => MODE === "demo" ? demo.updateTable(id, body) : route(`/api/tables/${id}`, "PATCH", body),
    remove: id => MODE === "demo" ? demo.deleteTable(id) : route(`/api/tables/${id}`, "DELETE"),
  },
  managers: { list: () => MODE === "demo" ? demo.managers() : route("/api/managers") },
  shifts: {
    list: (filters = {}) => MODE === "demo" ? demo.shifts(filters) : route(`/api/shifts${query(filters)}`),
    get: id => MODE === "demo" ? demo.shift(id) : route(`/api/shifts/${id}`),
    open: body => MODE === "demo" ? demo.openShift(body) : route("/api/shifts", "POST", body),
    close: id => MODE === "demo" ? demo.closeShift(id) : route(`/api/shifts/${id}/close`, "POST"),
    approve: id => MODE === "demo" ? demo.approveShift(id) : route(`/api/shifts/${id}/approve`, "POST"),
  },
  orders: {
    list: (filters = {}) => MODE === "demo" ? demo.orders() : route(`/api/orders${query(filters)}`),
    create: body => MODE === "demo" ? demo.createOrder(body) : route("/api/orders", "POST", body),
    update: (id, body) => MODE === "demo" ? demo.updateOrder(id, body) : route(`/api/orders/${id}`, "PATCH", body),
  },
  paymentMethods: { list: () => MODE === "demo" ? demo.methods() : route("/api/payment-methods") },
  invoices: {
    list: (filters = {}) => MODE === "demo" ? demo.invoices(filters) : route(`/api/invoices${query(filters)}`),
    create: body => MODE === "demo" ? demo.createInvoice(body) : route("/api/invoices", "POST", body),
    get: orderId => MODE === "demo" ? demo.invoice(orderId) : route(`/api/invoices/${orderId}`),
    pay: (orderId, body) => MODE === "demo" ? demo.pay(orderId, body) : route(`/api/invoices/${orderId}/payments`, "POST", body),
  },
  payments: {
    list: (filters = {}) => MODE === "demo" ? demo.payments(filters) : route(`/api/payments${query(filters)}`),
    get: id => MODE === "demo" ? demo.payment(id) : route(`/api/payments/${id}`),
  },
  employees: {
    list: (filters = {}) => MODE === "demo" ? demo.employees(filters) : route(`/api/employees${query(filters)}`),
    get: id => MODE === "demo" ? demo.employee(id) : route(`/api/employees/${id}`),
    create: body => MODE === "demo" ? demo.createEmployee(body) : route("/api/employees", "POST", body),
    update: (id, body) => MODE === "demo" ? demo.updateEmployee(id, body) : route(`/api/employees/${id}`, "PATCH", body),
    remove: id => MODE === "demo" ? demo.deleteEmployee(id) : route(`/api/employees/${id}`, "DELETE"),
  },
  reports: {
    shiftRevenue: id => MODE === "demo" ? demo.shiftRevenue(id) : route(`/api/reports/shift-revenue${query({ shift_id: id })}`),
    revenue: (filters = {}) => MODE === "demo" ? demo.revenue(filters) : route(`/api/reports/revenue${query(filters)}`),
  },
};
