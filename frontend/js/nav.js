import { isManager } from './state.js'

export const titles = {
  menu: 'Quản lý món ăn', groups: 'Nhóm món', tables: 'Khu vực & bàn', sales: 'Sơ đồ bàn', orders: 'Đơn hàng',
  invoices: 'Hóa đơn', payment: 'Thanh toán', shifts: 'Ca làm việc', employees: 'Nhân viên', reports: 'Báo cáo',
}

export function navigationFor() {
  const keys = isManager()
    ? ['menu', 'groups', 'tables', 'sales', 'orders', 'invoices', 'shifts', 'employees', 'reports']
    : ['sales', 'orders', 'invoices', 'shifts']
  return Object.fromEntries(keys.map(k => [k, titles[k]]))
}
