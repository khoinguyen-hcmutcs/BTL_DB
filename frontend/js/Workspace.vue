<script setup>
import { computed, nextTick, ref, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { api } from './api.js'
import { navigationFor } from './nav.js'
import { state, money, dateLabel, byId, errorMessage, orderTotal, message, reloadData, isManager } from './state.js'

const route = useRoute()
const router = useRouter()
const page = computed(() => route.name)
const pages = { menu: 'Quản lý món ăn', groups: 'Nhóm món', tables: 'Khu vực & bàn', sales: 'Sơ đồ bàn', orders: 'Đơn hàng' }
const navigation = computed(() => navigationFor())
const descriptions = {
  menu: 'Quản lý thực đơn, giá bán và trạng thái kinh doanh của từng món.',
  groups: 'Phân loại món ăn và theo dõi số món trong mỗi nhóm.',
  tables: 'Quản lý sơ đồ bàn và tình trạng phục vụ theo khu vực.',
  sales: 'Chọn bàn để tạo đơn hoặc mở đơn đang phục vụ.',
  orders: 'Tạo đơn, chọn bàn, thêm món và quản lý đơn đang phục vụ.'
}
const resources = { menu: 'menu', group: 'groups', area: 'areas', table: 'tables', order: 'orders' }
const labels = { menu: 'món ăn', group: 'nhóm món', area: 'khu vực', table: 'bàn' }
const menuStatuses = { DANG_BAN: 'Đang bán', NGUNG_BAN: 'Ngừng bán' }
const orderStatuses = { DANG_PHUC_VU: 'Đang phục vụ', HOAN_TAT: 'Hoàn tất' }
const selling = computed(() => state.menu.filter(m => m.status === 'DANG_BAN'))
const openOrders = computed(() => state.orders.filter(o => o.status === 'DANG_PHUC_VU'))
const activeShift = computed(() => state.shifts.find(s => s.status === 'DANG_MO' && Number(s.employee_id) === Number(state.user?.user_id)))
const selectedTables = ref([])
const menuSide = ref('')
const managers = ref([])
const sideDishes = computed(() => state.menu.filter(m => m.is_side_dish && m.id !== editor.value?.id))
const sideOptions = computed(() => {
  const ids = new Set((editor.value?.form.items || []).flatMap(i => byId(state.menu, i.menu_item_id)?.side_item_ids || []))
  return state.menu.filter(m => ids.has(m.id) && m.status === 'DANG_BAN')
})
const orderSearch = ref('')
const orderGroup = ref('')
const orderMenu = computed(() => state.menu.filter(m => !m.is_side_dish &&
  (!orderGroup.value || m.group_ids.includes(Number(orderGroup.value))) &&
  m.name.toLocaleLowerCase('vi').includes(orderSearch.value.trim().toLocaleLowerCase('vi'))
))
const menuResults = ref(null)
const freeTables = computed(() => state.tables.filter(t => t.status === 'TRONG'))
const groupCount = id => state.menu.filter(m => m.group_ids.includes(id)).length
const areaCount = id => state.tables.filter(t => t.area_id === id).length
const nameOf = (list, id, fallback = 'Không rõ') => byId(list, id)?.name || fallback
const selectedArea = computed(() => byId(state.areas, state.areaId))
const visibleTables = computed(() => selectedArea.value ? state.tables.filter(t => t.area_id === selectedArea.value.id) : state.tables)
const menuRows = computed(() => [...(menuResults.value ?? state.menu.filter(m =>
  m.name.toLocaleLowerCase('vi').includes(state.menuSearch.trim().toLocaleLowerCase('vi')) &&
  (!state.menuGroup || m.group_ids.includes(Number(state.menuGroup))) &&
  (!state.menuStatus || m.status === state.menuStatus) &&
  (menuSide.value === '' || String(m.is_side_dish) === menuSide.value)
))].sort((a, b) => state.menuSort === 'price_asc' ? a.price - b.price : state.menuSort === 'price_desc' ? b.price - a.price : a.name.localeCompare(b.name, 'vi')))
const orderRows = computed(() => {
  const search = state.orderSearch.trim().toLowerCase()
  return state.orders.filter(o => (!state.orderStatus || o.status === state.orderStatus) &&
    (String(o.id).includes(search) || o.table_ids.some(id => nameOf(state.tables, id, '').toLowerCase().includes(search))))
})
const stats = computed(() => ({
  menu: [['Tổng số món', state.menu.length, 'Tất cả món trong hệ thống'], ['Đang kinh doanh', selling.value.length, 'Món đang được bán'], ['Nhóm món', state.groups.length, 'Nhóm thực đơn hiện có']],
  groups: [['Tổng nhóm món', state.groups.length, 'Danh mục thực đơn'], ['Món đã phân nhóm', state.menu.filter(m => m.group_ids.length).length, 'Số món có ít nhất một nhóm'], ['Lượt gán nhóm', state.menu.reduce((s, m) => s + m.group_ids.length, 0), 'Một món có thể thuộc nhiều nhóm']],
  tables: [['Khu vực', state.areas.length, 'Khu vực phục vụ'], ['Bàn trống', freeTables.value.length, 'Có thể tạo đơn mới'], ['Bàn đang phục vụ', state.tables.length - freeTables.value.length, 'Đã liên kết đơn đang mở']],
  sales: [],
  orders: [['Tổng đơn hàng', state.orders.length, 'Bao gồm đơn hoàn tất'], ['Đang phục vụ', openOrders.value.length, 'Có thể cập nhật món'], ['Giá trị đơn đang mở', money(openOrders.value.reduce((s, o) => s + orderTotal(o), 0)), 'Tổng tạm tính, chưa thanh toán']]
})[page.value])

const dialog = ref(null)
const editor = ref(null)
const error = ref('')
const saving = ref(false)
const itemPrice = item => item.unit_price ?? byId(state.menu, item.menu_item_id)?.price ?? 0
const cartTotal = computed(() => (editor.value?.form.items || []).reduce((sum, item) => sum + itemPrice(item) * item.quantity, 0))
const availableTables = computed(() => state.tables.filter(t => editor.value?.id ? byId(state.orders, editor.value.id)?.table_ids.includes(t.id) : t.status === 'TRONG'))

function handleError(err, inEditor = false) {
  if (err.status === 401) {
    dialog.value?.close()
    state.user = null
    router.replace('/login')
    message('Phiên đăng nhập đã hết hạn', true)
  } else if (inEditor) error.value = errorMessage(err)
  else message(errorMessage(err), true)
}

watch([page, () => state.menu, () => state.menuSearch, () => state.menuGroup, () => state.menuStatus, () => state.menuSort, menuSide], async (_, __, onCleanup) => {
  menuResults.value = null
  if (page.value !== 'menu' || api.mode === 'demo') return
  let current = true
  onCleanup(() => { current = false })
  try {
    const rows = await api.menu.list({ search: state.menuSearch.trim(), group_id: state.menuGroup, status: state.menuStatus, is_side_dish: menuSide.value, sort: state.menuSort === 'name' ? 'name' : '' })
    if (current) menuResults.value = rows
  } catch (err) { if (current) handleError(err) }
}, { immediate: true })

function selectTable(table) {
  if (table.status !== 'TRONG') {
    const order = openOrders.value.find(o => o.table_ids.includes(table.id))
    if (order) openEditor('order', order.id)
    else message('Không tìm thấy đơn đang phục vụ của bàn này', true)
    return
  }
  selectedTables.value = selectedTables.value.includes(table.id)
    ? selectedTables.value.filter(id => id !== table.id)
    : [...selectedTables.value, table.id]
}

async function logout() {
  try {
    await api.auth.logout()
    state.user = null
    await router.replace('/login')
  } catch (err) { handleError(err) }
}

async function openEditor(type, id = null, tableIds = []) {
  if (type !== 'order' && !isManager()) return
  const item = byId(state[resources[type]], id)
  const shift = activeShift.value
  if (type === 'menu' && !state.groups.length) return message('Cần tạo nhóm món trước', true)
  if (type === 'table' && !state.areas.length) return message('Cần tạo khu vực trước', true)
  if (type === 'order' && !item && !shift) return message('Không có ca đang mở để tạo đơn', true)
  if (type === 'area') {
    try { managers.value = await api.managers.list() } catch (err) { return handleError(err) }
  }
  const forms = {
    menu: () => ({ name: item?.name || '', price: item?.price ?? '', status: item?.status || 'DANG_BAN', group_ids: [...(item?.group_ids || [])], is_side_dish: item?.is_side_dish ?? false, side_item_ids: [...(item?.side_item_ids || [])] }),
    group: () => ({ name: item?.name || '' }),
    area: () => ({ name: item?.name || '', manager_id: item?.manager_id ?? (managers.value.find(m => m.id === state.user.user_id) ?? managers.value[0])?.id, is_virtual: item?.is_virtual ?? false }),
    table: () => ({ name: item?.name || '', area_id: item?.area_id ?? selectedArea.value?.id ?? state.areas[0]?.id }),
    order: () => ({ shift_id: item?.shift_id || shift?.id, table_ids: [...(item?.table_ids || tableIds)], items: (item?.items || []).map(i => ({ ...i })), note: item?.note || '' })
  }
  if (type === 'order') {
    orderGroup.value = ''
    orderSearch.value = ''
  }
  editor.value = { type, id, form: forms[type]() }
  error.value = ''
  await nextTick()
  dialog.value.showModal()
}

function changeItem(id, delta) {
  if (delta > 0 && byId(state.menu, id)?.status !== 'DANG_BAN') return
  const form = editor.value.form
  const item = form.items.find(i => i.menu_item_id === id)
  if (editor.value.id) { // sửa đơn: BE chỉ cho đổi số lượng của dòng đã có (tối thiểu 1) và ghi chú
    if (item) item.quantity = Math.max(1, item.quantity + delta)
    return
  }
  if (item) {
    item.quantity += delta
    if (item.quantity < 1) form.items.splice(form.items.indexOf(item), 1)
  } else if (delta > 0) form.items.push({ menu_item_id: id, quantity: 1, unit_price: byId(state.menu, id)?.price ?? 0 })
  // món kèm phải đi cùng một món có gắn món kèm đó, nếu không BE trả 400
  const attached = new Set(form.items.flatMap(i => byId(state.menu, i.menu_item_id)?.side_item_ids || []))
  form.items = form.items.filter(i => !byId(state.menu, i.menu_item_id)?.is_side_dish || attached.has(i.menu_item_id))
}

async function save(goPayment = false) {
  const { type, id, form } = editor.value
  const payload = { ...form }
  if (type === 'menu') {
    payload.price = Number(form.price)
    if (!Number.isInteger(payload.price) || payload.price < 0) { error.value = 'Giá niêm yết phải là số nguyên không âm'; return }
    payload.is_side_dish = Boolean(form.is_side_dish)
    payload.side_item_ids = state.menu.filter(m => m.is_side_dish && form.side_item_ids.includes(m.id)).map(m => m.id)
    payload.group_ids = state.groups.filter(g => form.group_ids.includes(g.id)).map(g => g.id)
  }
  if (type === 'area') { payload.manager_id = Number(form.manager_id); payload.is_virtual = Boolean(form.is_virtual) }
  if (type === 'table') payload.area_id = Number(form.area_id)
  if (type === 'order') {
    payload.table_ids = [...form.table_ids]
    payload.items = form.items.map(({ menu_item_id, quantity }) => ({ menu_item_id, quantity }))
    if (id) { // PATCH đơn chỉ nhận note và các dòng có số lượng thay đổi
      delete payload.shift_id; delete payload.table_ids
      const original = byId(state.orders, id)
      payload.items = payload.items.filter(i => original?.items.find(x => x.menu_item_id === i.menu_item_id)?.quantity !== i.quantity)
      if (!payload.items.length) delete payload.items
    }
  }
  saving.value = true
  error.value = ''
  try {
    const resource = api[resources[type]]
    const saved = id ? await resource.update(id, payload) : await resource.create(payload)
    dialog.value.close()
    message(type === 'order' ? 'Đã lưu đơn hàng' : id ? 'Đã cập nhật thành công' : 'Đã tạo mới thành công')
    try { await reloadData() } catch (err) {
      handleError(err)
      if (err.status === 401) return
    }
    if (type === 'order') {
      selectedTables.value = []
      if (goPayment && router.hasRoute('payment')) await router.push({ name: 'payment', query: { order_id: saved?.id ?? id } })
      else await router.replace('/sales')
    }
  } catch (err) {
    handleError(err, true)
    if (type === 'order' && err.status === 409) {
      try {
        await reloadData()
        if ((payload.table_ids ?? form.table_ids).some(id => !availableTables.value.some(t => t.id === id))) {
          selectedTables.value = selectedTables.value.filter(id => freeTables.value.some(t => t.id === id))
          dialog.value.close()
          message(errorMessage(err), true)
          await router.replace('/sales')
        }
      } catch (refreshError) { handleError(refreshError) }
    }
  }
  finally { saving.value = false }
}

async function removeItem(type, id) {
  const item = byId(state[resources[type]], id)
  if (!item || !window.confirm(`Xóa ${type === 'menu' ? 'món' : type === 'group' ? 'nhóm' : labels[type]} "${item.name}"?`)) return
  try {
    await api[resources[type]].remove(id)
    await reloadData()
    message('Đã xóa thành công')
  } catch (err) {
    if (type === 'menu' && err.status === 409) message(`${errorMessage(err)}. Có thể chuyển sang Ngừng bán.`, true)
    else handleError(err)
  }
}
</script>

<template>
  <div v-if="state.user" class="d-flex flex-column flex-md-row min-vh-100">
    <aside class="sidebar brand-bg text-white p-3 d-flex flex-column flex-shrink-0">
      <div class="mb-4"><b>Restaurant POS</b><small class="d-block text-white-50">Quản lý nhà hàng</small></div>
      <small class="text-white-50 mb-2 d-none d-md-block">CHỨC NĂNG</small>
      <nav class="nav nav-pills flex-column gap-1" aria-label="Chức năng">
        <RouterLink v-for="(name, key) in navigation" :key="key" :to="`/${key}`" replace active-class="active" class="nav-link">{{ name }}</RouterLink>
      </nav>
      <div class="mt-auto pt-3">
        <b>{{ state.user.display_name }}</b><small class="d-block text-white-50">{{ isManager() ? 'Quản lý' : 'Nhân viên' }}</small>
        <button class="btn btn-outline-light btn-sm mt-2" @click="logout">Đăng xuất</button>
      </div>
    </aside>
    <div class="workspace flex-grow-1">
      <header class="bg-white border-bottom px-3 px-lg-4 py-3 d-flex justify-content-between align-items-center gap-2">
        <span>{{ isManager() ? 'Quản lý' : 'Bán hàng' }} / <b>{{ pages[page] }}</b></span>
        <small class="text-secondary d-none d-sm-inline">{{ dateLabel(new Date()) }}</small>
      </header>
      <main class="p-3 p-lg-4">
        <div class="d-flex justify-content-between align-items-start gap-3 flex-wrap mb-4">
          <div><h1 class="h3 mb-1">{{ pages[page] }}</h1><p class="text-secondary small mb-0">{{ descriptions[page] }}</p></div>
          <div v-if="page !== 'sales'" class="d-flex gap-2">
            <button v-if="page === 'tables'" class="btn btn-outline-secondary" @click="openEditor('area')">＋ Khu vực</button>
            <button class="btn btn-success" @click="openEditor({ menu: 'menu', groups: 'group', tables: 'table', orders: 'order' }[page])">＋ {{ { menu: 'Thêm món ăn', groups: 'Thêm nhóm', tables: 'Thêm bàn', orders: 'Tạo đơn hàng' }[page] }}</button>
          </div>
        </div>
        <div v-if="page !== 'sales'" class="row g-3 mb-4">
          <div v-for="[title, value, hint] in stats" :key="title" class="col-12 col-sm-4"><div class="card h-100"><div class="card-body"><small class="text-secondary">{{ title }}</small><strong class="d-block fs-4 my-1">{{ value }}</strong><small class="text-secondary">{{ hint }}</small></div></div></div>
        </div>

        <section v-if="page === 'menu'" class="card">
          <div class="card-body border-bottom row g-2 m-0">
            <div class="col-12 col-lg"><input v-model="state.menuSearch" class="form-control" placeholder="Tìm kiếm tên món..." aria-label="Tìm kiếm tên món"></div>
            <div class="col-6 col-lg-auto"><select v-model="state.menuGroup" class="form-select" aria-label="Lọc nhóm món"><option value="">Tất cả nhóm</option><option v-for="g in state.groups" :key="g.id" :value="g.id">{{ g.name }}</option></select></div>
            <div class="col-6 col-lg-auto"><select v-model="state.menuStatus" class="form-select" aria-label="Lọc trạng thái"><option value="">Mọi trạng thái</option><option v-for="(label, value) in menuStatuses" :value="value" :key="value">{{ label }}</option></select></div>
            <div class="col-6 col-lg-auto"><select v-model="menuSide" class="form-select" aria-label="Lọc loại món"><option value="">Món chính và món kèm</option><option value="false">Món chính</option><option value="true">Món kèm</option></select></div>
            <div class="col-12 col-lg-auto"><select v-model="state.menuSort" class="form-select" aria-label="Sắp xếp món"><option value="name">Tên A–Z</option><option value="price_asc">Giá thấp → cao</option><option value="price_desc">Giá cao → thấp</option></select></div>
          </div>
          <div class="table-responsive"><table class="table table-hover align-middle mb-0">
            <thead class="table-light"><tr><th>Mã món</th><th>Tên món</th><th>Nhóm món</th><th>Đơn giá</th><th>Trạng thái</th><th class="text-end">Thao tác</th></tr></thead>
            <tbody>
              <tr v-for="m in menuRows" :key="m.id"><td>#{{ m.id }}</td><td><b>{{ m.name }}</b><span v-if="m.is_side_dish" class="badge text-bg-info ms-2">Món kèm</span></td><td><span v-for="id in m.group_ids" :key="id" class="badge text-bg-light me-1">{{ nameOf(state.groups, id) }}</span></td><td>{{ money(m.price) }}</td><td><span class="badge" :class="m.status === 'DANG_BAN' ? 'text-bg-success' : 'text-bg-secondary'">{{ m.status === 'DANG_BAN' ? 'Đang bán' : 'Ngừng bán' }}</span></td><td class="text-end text-nowrap"><button class="btn btn-sm btn-outline-secondary me-1" @click="openEditor('menu', m.id)">Sửa</button><button class="btn btn-sm btn-outline-danger" @click="removeItem('menu', m.id)">Xóa</button></td></tr>
              <tr v-if="!menuRows.length"><td colspan="6" class="text-center py-5 text-secondary"><b class="d-block">Chưa có dữ liệu</b>Không có món phù hợp với bộ lọc.</td></tr>
            </tbody>
          </table></div>
        </section>

        <section v-else-if="page === 'groups'" class="row g-3">
          <div v-for="g in state.groups" :key="g.id" class="col-12 col-md-6 col-xl-4"><div class="card h-100"><div class="card-body">
            <div class="d-flex justify-content-between align-items-start gap-2 mb-3"><div><b>{{ g.name }}</b><small class="d-block text-secondary">Mã nhóm #{{ g.id }}</small></div><span class="badge text-bg-light">{{ groupCount(g.id) }} món</span></div>
            <button class="btn btn-sm btn-outline-secondary me-2" @click="openEditor('group', g.id)">Đổi tên</button><button class="btn btn-sm btn-outline-danger" @click="removeItem('group', g.id)">Xóa</button>
          </div></div></div>
          <div v-if="!state.groups.length" class="text-center py-5 text-secondary"><b class="d-block">Chưa có dữ liệu</b>Chưa có nhóm món.</div>
        </section>

        <template v-else-if="page === 'sales'">
          <div class="card card-body mb-3 d-flex flex-row flex-wrap align-items-center justify-content-between gap-2">
            <span>{{ activeShift ? `Ca #${activeShift.id} đang mở` : 'Bạn chưa có ca đang mở' }} · {{ state.user.display_name }}</span>
            <RouterLink v-if="router.hasRoute('shifts')" :to="{ name: 'shifts' }" class="btn btn-outline-secondary btn-sm">{{ activeShift ? 'Quản lý ca' : 'Mở ca' }}</RouterLink>
          </div>
          <div class="d-flex flex-wrap gap-2 mb-3">
            <button class="btn rounded-pill" :class="state.areaId === 'all' ? 'btn-success' : 'btn-outline-secondary'" @click="state.areaId = 'all'">Tất cả</button>
            <button v-for="a in state.areas" :key="a.id" class="btn rounded-pill" :class="selectedArea?.id === a.id ? 'btn-success' : 'btn-outline-secondary'" @click="state.areaId = a.id">{{ a.name }}</button>
          </div>
          <div class="table-grid mb-3">
            <button v-for="t in visibleTables" :key="t.id" class="btn border rounded p-3" :class="[t.status === 'TRONG' ? 'seat-free' : 'seat-busy', { 'seat-selected': selectedTables.includes(t.id) }]" :aria-pressed="t.status === 'TRONG' ? selectedTables.includes(t.id) : undefined" @click="selectTable(t)">
              <b>{{ t.name }}</b><small class="d-block">{{ nameOf(state.areas, t.area_id) }}</small>
              <small class="d-block">{{ selectedTables.includes(t.id) && t.status === 'TRONG' ? 'Đã chọn' : t.status === 'TRONG' ? 'Trống' : 'Đang phục vụ' }}</small>
            </button>
          </div>
          <p v-if="!visibleTables.length" class="text-secondary">Chưa có bàn trong khu vực này.</p>
          <button class="btn btn-success" :disabled="!selectedTables.length || !activeShift" @click="openEditor('order', null, selectedTables)">Tạo đơn cho {{ selectedTables.length }} bàn</button>
        </template>

        <template v-else-if="page === 'tables'">
          <div class="d-flex gap-2 flex-wrap mb-3">
            <button class="btn" :class="state.areaId === 'all' ? 'btn-success' : 'btn-outline-secondary'" @click="state.areaId = 'all'">Tất cả ({{ state.tables.length }})</button>
            <button v-for="a in state.areas" :key="a.id" class="btn" :class="selectedArea?.id === a.id ? 'btn-success' : 'btn-outline-secondary'" @click="state.areaId = a.id">{{ a.name }} ({{ areaCount(a.id) }})</button>
          </div>
          <div v-if="selectedArea" class="card card-body d-flex flex-row flex-wrap justify-content-between align-items-center gap-2 mb-3"><div><b>{{ selectedArea.name }}</b><small class="d-block text-secondary">Quản lý #{{ selectedArea.manager_id }}<span v-if="selectedArea.is_virtual" class="badge text-bg-info ms-2">Khu vực ảo</span></small></div><div><button class="btn btn-sm btn-outline-secondary me-2" @click="openEditor('area', selectedArea.id)">Sửa khu vực</button><button class="btn btn-sm btn-outline-danger" @click="removeItem('area', selectedArea.id)">Xóa khu vực</button></div></div>
          <section class="row g-3">
            <div v-for="t in visibleTables" :key="t.id" class="col-6 col-lg-4 col-xl-3"><div class="card h-100" :class="{ 'table-busy': t.status !== 'TRONG' }"><div class="card-body">
              <div class="d-flex justify-content-between text-secondary mb-2"><span>▣</span><small>#{{ t.id }}</small></div><b>{{ t.name }}</b><small class="d-block text-secondary mb-2">{{ nameOf(state.areas, t.area_id) }}</small>
              <span class="badge mb-3" :class="t.status === 'TRONG' ? 'text-bg-success' : 'status-busy'">{{ t.status === 'TRONG' ? 'Bàn trống' : 'Đang phục vụ' }}</span>
              <div><button class="btn btn-sm btn-outline-secondary me-1" @click="openEditor('table', t.id)">Sửa</button><button class="btn btn-sm btn-outline-danger" @click="removeItem('table', t.id)">Xóa</button></div>
            </div></div></div>
            <div v-if="!visibleTables.length" class="text-center py-5 text-secondary"><b class="d-block">Chưa có dữ liệu</b>Chưa có bàn nào trong khu vực này.</div>
          </section>
        </template>

        <template v-else-if="page === 'orders'">
          <div class="card card-body mb-3"><div class="row g-2"><div class="col"><input v-model="state.orderSearch" class="form-control" placeholder="Tìm mã đơn hoặc tên bàn..." aria-label="Tìm đơn"></div><div class="col-auto"><select v-model="state.orderStatus" class="form-select" aria-label="Lọc trạng thái đơn"><option value="">Tất cả trạng thái</option><option v-for="(label, value) in orderStatuses" :key="value" :value="value">{{ label }}</option></select></div></div></div>
          <section class="row g-3">
            <div v-for="o in orderRows" :key="o.id" class="col-12 col-lg-6 col-xl-4"><article class="card h-100"><div class="card-body">
              <div class="d-flex justify-content-between align-items-center gap-2"><h3 class="h5 mb-0">Đơn #{{ o.id }}</h3><span class="badge" :class="o.status === 'DANG_PHUC_VU' ? 'status-busy' : 'text-bg-secondary'">{{ orderStatuses[o.status] || 'Đã hủy' }}</span></div>
              <div class="small text-secondary my-3 d-grid gap-2"><span>Bàn: <b>{{ o.table_ids.map(id => nameOf(state.tables, id, `#${id}`)).join(', ') }}</b></span><span>{{ o.items.reduce((s, i) => s + i.quantity, 0) }} phần · {{ dateLabel(o.created_at) }}</span><span>{{ o.note || 'Không có ghi chú' }}</span></div>
              <strong class="fs-5 text-success">{{ money(orderTotal(o)) }}</strong>
              <footer class="border-top mt-3 pt-3 d-flex justify-content-between align-items-center"><small class="text-secondary">Ca #{{ o.shift_id }}</small><button v-if="o.status === 'DANG_PHUC_VU'" class="btn btn-sm btn-outline-secondary" @click="openEditor('order', o.id)">Xem / Sửa đơn</button><small v-else class="text-secondary">Đã kết thúc</small></footer>
            </div></article></div>
            <div v-if="!orderRows.length" class="text-center py-5 text-secondary"><b class="d-block">Chưa có dữ liệu</b>Không có đơn hàng phù hợp.</div>
          </section>
        </template>
      </main>
    </div>

    <dialog ref="dialog" :class="{ 'order-dialog': editor?.type === 'order' }" aria-label="Biểu mẫu chỉnh sửa" @close="editor = null">
      <template v-if="editor">
        <header class="border-bottom p-3 d-flex justify-content-between align-items-start gap-2">
          <div><h2 class="h5 mb-0">{{ editor.type === 'order' ? (editor.id ? `Cập nhật đơn #${editor.id}` : 'Gọi món') : `${editor.id ? 'Sửa' : 'Thêm'} ${labels[editor.type]}` }}</h2><small v-if="editor.type === 'order'" class="text-secondary">Ca #{{ editor.form.shift_id }} · {{ editor.form.table_ids.map(id => nameOf(state.tables, id)).join(' + ') }}</small></div>
          <button class="btn-close" type="button" aria-label="Đóng" @click="dialog.close()"></button>
        </header>
        <form @submit.prevent="save()">
          <div v-if="editor.type === 'order'" class="row g-0">
            <div class="col-md-7 p-3 order-pane">
              <h3 class="h6">Chọn bàn phục vụ</h3>
              <div class="d-flex flex-wrap gap-2 mb-4"><label v-for="t in availableTables" :key="t.id" class="border rounded p-2 small"><input v-model="editor.form.table_ids" :value="t.id" type="checkbox" class="form-check-input me-1" :disabled="!!editor.id">{{ t.name }}</label></div>
              <h3 v-if="!editor.id" class="h6">Gọi món</h3>
              <p v-else class="alert alert-info small">Đơn đang phục vụ chỉ sửa được ghi chú và số lượng các món đã có.</p>
              <div v-if="!editor.id" class="row g-3">
                <div class="col-sm-4"><div class="d-flex flex-column gap-1">
                  <button type="button" class="btn text-start" :class="!orderGroup ? 'btn-success' : 'btn-outline-secondary'" @click="orderGroup = ''">Tất cả món</button>
                  <button v-for="g in state.groups" :key="g.id" type="button" class="btn text-start" :class="orderGroup === g.id ? 'btn-success' : 'btn-outline-secondary'" @click="orderGroup = g.id">{{ g.name }}</button>
                </div></div>
                <div class="col-sm-8">
                  <input v-model="orderSearch" class="form-control mb-2" placeholder="Tìm món..." aria-label="Tìm món gọi">
                  <div class="table-grid"><button v-for="m in orderMenu" :key="m.id" type="button" class="btn btn-outline-secondary text-start p-2" :disabled="m.status !== 'DANG_BAN'" @click="changeItem(m.id, 1)"><b>{{ m.name }}</b><small class="d-block">{{ m.status === 'DANG_BAN' ? money(m.price) : 'Ngừng bán' }}</small></button></div>
                  <p v-if="!orderMenu.length" class="text-secondary small">Không có món phù hợp.</p>
                  <div v-if="sideOptions.length" class="mt-3"><h4 class="h6">Món kèm</h4><div class="table-grid"><button v-for="m in sideOptions" :key="m.id" type="button" class="btn btn-outline-secondary text-start p-2" @click="changeItem(m.id, 1)"><b>{{ m.name }}</b><small class="d-block">{{ money(m.price) }}</small></button></div></div>
                </div>
              </div>
            </div>
            <div class="col-md-5 bg-light border-start p-3 order-pane d-flex flex-column">
              <h3 class="h6">Giỏ hàng</h3><p v-if="!editor.form.items.length" class="small text-secondary">Chưa chọn món nào.</p>
              <div v-for="i in editor.form.items" :key="i.menu_item_id" class="border-bottom py-2"><b class="small">{{ nameOf(state.menu, i.menu_item_id, `Món #${i.menu_item_id}`) }}</b><div class="d-flex align-items-center justify-content-between gap-2 mt-1"><div class="d-flex align-items-center gap-2"><button class="btn btn-sm btn-outline-secondary" type="button" aria-label="Giảm số lượng" :disabled="!!editor.id && i.quantity <= 1" @click="changeItem(i.menu_item_id, -1)">−</button>{{ i.quantity }}<button class="btn btn-sm btn-outline-secondary" type="button" aria-label="Tăng số lượng" :disabled="byId(state.menu, i.menu_item_id)?.status !== 'DANG_BAN'" @click="changeItem(i.menu_item_id, 1)">＋</button></div><b>{{ money(itemPrice(i) * i.quantity) }}</b></div></div>
              <label for="order-note" class="form-label mt-3">Ghi chú đơn hàng</label><textarea v-model="editor.form.note" id="order-note" maxlength="255" class="form-control" rows="2" placeholder="Ví dụ: ít hành..."></textarea>
              <div class="mt-auto pt-3"><div class="d-flex justify-content-between border-top pt-3 fw-bold">Tạm tính <span>{{ money(cartTotal) }}</span></div><div v-if="error" class="alert alert-danger mt-3 mb-0" role="alert">{{ error }}</div><button class="btn btn-success w-100 mt-3" :disabled="saving">Lưu đơn</button><button v-if="router.hasRoute('payment')" type="button" class="btn btn-outline-secondary w-100 mt-2" :disabled="saving" @click="save(true)">Lập hóa đơn</button></div>
            </div>
          </div>
          <div v-else class="p-3 d-grid gap-3">
            <div><label for="f-name" class="form-label">{{ { menu: 'Tên món ăn', group: 'Tên nhóm món', area: 'Tên khu vực', table: 'Tên bàn' }[editor.type] }}</label><input v-model="editor.form.name" id="f-name" class="form-control" :maxlength="editor.type === 'menu' ? 150 : editor.type === 'table' ? 50 : 100" required></div>
            <template v-if="editor.type === 'menu'">
              <div class="row g-2"><div class="col-sm-6"><label for="f-price" class="form-label">Giá niêm yết (VND)</label><input v-model.number="editor.form.price" id="f-price" class="form-control" type="number" min="0" step="1" required></div><div class="col-sm-6"><label for="f-status" class="form-label">Trạng thái</label><select v-model="editor.form.status" id="f-status" class="form-select"><option v-for="(label, value) in menuStatuses" :key="value" :value="value">{{ label }}</option></select></div></div>
              <div><div class="form-label">Nhóm món</div><div class="d-flex flex-wrap gap-2"><label v-for="g in state.groups" :key="g.id" class="border rounded p-2 small"><input v-model="editor.form.group_ids" :value="g.id" class="form-check-input me-1" type="checkbox">{{ g.name }}</label></div><small class="text-secondary">Mỗi món có thể thuộc nhiều nhóm.</small></div>
              <div class="form-check"><input v-model="editor.form.is_side_dish" id="f-side" class="form-check-input" type="checkbox"><label for="f-side" class="form-check-label">Đây là món ăn kèm (ẩn khỏi thực đơn chính)</label></div>
              <div v-if="sideDishes.length"><div class="form-label">Món kèm có thể chọn cùng món này</div><div class="d-flex flex-wrap gap-2"><label v-for="m in sideDishes" :key="m.id" class="border rounded p-2 small"><input v-model="editor.form.side_item_ids" :value="m.id" class="form-check-input me-1" type="checkbox">{{ m.name }}</label></div></div>
            </template>
            <div v-else-if="editor.type === 'area'" class="d-grid gap-3"><div><label for="f-manager" class="form-label">Người quản lý</label><select v-model="editor.form.manager_id" id="f-manager" class="form-select" required><option v-for="m in managers" :key="m.id" :value="m.id">{{ m.last_name }} {{ m.first_name }}{{ m.management_level ? ' (' + m.management_level + ')' : '' }}</option></select></div><div class="form-check"><input v-model="editor.form.is_virtual" id="f-virtual" class="form-check-input" type="checkbox"><label for="f-virtual" class="form-check-label">Khu vực ảo (đơn trực tuyến)</label></div></div>
            <div v-else-if="editor.type === 'table'"><label for="f-area" class="form-label">Khu vực</label><select v-model="editor.form.area_id" id="f-area" class="form-select" required><option v-for="a in state.areas" :key="a.id" :value="a.id">{{ a.name }}</option></select></div>
            <div v-if="error" class="alert alert-danger mb-0" role="alert">{{ error }}</div>
            <div class="border-top pt-3 d-flex justify-content-end gap-2"><button type="button" class="btn btn-outline-secondary" @click="dialog.close()">Hủy</button><button class="btn btn-success" :disabled="saving">{{ editor.id ? 'Lưu thay đổi' : 'Tạo mới' }}</button></div>
          </div>
        </form>
      </template>
    </dialog>
  </div>
</template>
