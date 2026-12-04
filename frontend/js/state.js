import { reactive } from 'vue'
import { api } from './api.js'

export const state = reactive({
  user: null, menu: [], groups: [], areas: [], tables: [], orders: [], shifts: [],
  menuSearch: '', menuGroup: '', menuStatus: '', menuSort: 'name',
  areaId: 'all', orderSearch: '', orderStatus: '', toast: '', toastError: false
})

export const isManager = () => state.user?.role === 'QUAN_LY'
export const home = () => isManager() ? '/menu' : '/sales'

export const loadUser = () => api.auth.me()

export const money = value => `${Number(value || 0).toLocaleString('vi-VN')} ₫`
export const dateLabel = value => new Date(value).toLocaleDateString('vi-VN', { day: '2-digit', month: '2-digit', year: 'numeric' })
export const byId = (list, id) => list.find(item => item.id === Number(id))
export const errorMessage = error => error?.message || 'Có lỗi xảy ra'
export const orderTotal = order => order.items.reduce((sum, item) => sum + item.quantity * item.unit_price, 0)

let timer
export function message(text, error = false) {
  state.toast = text
  state.toastError = error
  clearTimeout(timer)
  timer = setTimeout(() => state.toast = '', 3200)
}

export async function reloadData() {
  const [menu, groups, areas, tables, orders, shifts] = await Promise.all([
    api.menu.list(), api.groups.list(), api.areas.list(), api.tables.list(), api.orders.list(), api.shifts.list({ status: 'DANG_MO' })
  ])
  Object.assign(state, { menu, groups, areas, tables, orders, shifts })
  if (state.areaId !== 'all' && !byId(areas, state.areaId)) state.areaId = 'all'
}

let initialized = false
export async function initialize() {
  if (initialized) return
  initialized = true
  try {
    const user = await loadUser()
    await reloadData()
    state.user = user
  } catch (err) {
    state.user = null
    if (err.status !== 401) message(errorMessage(err), true)
  }
}

export const dateTime = value => value ? new Date(value).toLocaleString('vi-VN') : '—'

export function fail(error, router) {
  if (error?.status === 401) { state.user = null; router.replace('/login'); return }
  message(errorMessage(error), true)
}
