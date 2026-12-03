<script setup>
import { computed, onMounted, reactive, ref } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { api } from './api.js'
import Layout from './Layout.vue'
import { state, byId, money, dateTime, orderTotal, message, reloadData, fail } from './state.js'

const route = useRoute()
const router = useRouter()
const orderId = Number(route.query.order_id)
const order = ref(null)
const invoice = ref(null)
const methods = ref([])
const receipt = ref(null)
const form = reactive({ method_id: '', cash_received: '', note: '' })
const local = ref(null) // tiền khách đưa và tiền thừa chỉ tính trên giao diện, BE không lưu
const error = ref('')
const saving = ref(false)

const method = computed(() => methods.value.find(m => m.id === Number(form.method_id)))
const total = computed(() => invoice.value?.total ?? (order.value ? orderTotal(order.value) : 0))
const change = computed(() => method.value && !method.value.is_online && form.cash_received !== '' ? Number(form.cash_received) - total.value : null)
const itemName = id => byId(state.menu, id)?.name ?? `Món #${id}`
const methodName = id => methods.value.find(m => m.id === id)?.name ?? `#${id}`
const paid = computed(() => invoice.value?.status === 'DA_THANH_TOAN')

async function load() {
  if (!Number.isInteger(orderId) || orderId <= 0) { router.replace('/invoices'); return }
  try {
    const [orders, list] = await Promise.all([api.orders.list(), api.paymentMethods.list()])
    order.value = orders.find(o => o.id === orderId) ?? null
    methods.value = list
    form.method_id = list[0]?.id ?? ''
    try { invoice.value = await api.invoices.get(orderId) } catch (err) { if (err.status !== 404) throw err }
    if (invoice.value?.payment_id) receipt.value = await api.payments.get(invoice.value.payment_id)
    if (!order.value) message('Không tìm thấy đơn hàng', true)
  } catch (err) { fail(err, router) }
}

async function createInvoice() {
  saving.value = true
  try { invoice.value = await api.invoices.create({ order_id: orderId }); message('Đã lập hóa đơn') }
  catch (err) { fail(err, router) }
  finally { saving.value = false }
}

async function submit() {
  error.value = ''
  if (!method.value) { error.value = 'Hãy chọn phương thức thanh toán'; return }
  const online = method.value.is_online
  if (!online) {
    const cash = Number(form.cash_received)
    if (form.cash_received === '' || !Number.isFinite(cash)) { error.value = 'Nhập số tiền khách đưa'; return }
    if (cash < total.value) { error.value = `Tiền khách đưa phải không nhỏ hơn ${money(total.value)}`; return }
  }
  saving.value = true
  try {
    const note = form.note.trim()
    receipt.value = await api.invoices.pay(orderId, { method_id: method.value.id, amount: total.value, ...(note ? { note } : {}) })
    local.value = online ? null : { received: Number(form.cash_received), change: Number(form.cash_received) - total.value }
    invoice.value = await api.invoices.get(orderId)
    await reloadData()
    message('Thanh toán thành công')
  } catch (err) { fail(err, router) }
  finally { saving.value = false }
}
onMounted(load)
</script>

<template>
  <Layout description="Lập hóa đơn cho đơn hàng và nhận thanh toán bằng một phương thức.">
    <div v-if="order" class="row g-3">
      <section class="col-lg-7"><div class="card card-body">
        <h2 class="h5">Đơn #{{ order.id }}</h2>
        <table class="table mb-2">
          <thead><tr><th>Món</th><th class="text-end">SL</th><th class="text-end">Đơn giá</th><th class="text-end">Thành tiền</th></tr></thead>
          <tbody><tr v-for="i in order.items" :key="i.menu_item_id">
            <td>{{ itemName(i.menu_item_id) }}</td><td class="text-end">{{ i.quantity }}</td><td class="text-end">{{ money(i.unit_price) }}</td><td class="text-end">{{ money(i.quantity * i.unit_price) }}</td>
          </tr></tbody>
        </table>
        <div class="d-flex justify-content-between fs-5 fw-bold"><span>Tổng phải thu</span><span>{{ money(total) }}</span></div>
        <small v-if="order.note" class="text-secondary">Ghi chú: {{ order.note }}</small>
      </div></section>

      <section class="col-lg-5"><div class="card card-body">
        <template v-if="!invoice">
          <h2 class="h5">Chưa có hóa đơn</h2>
          <p class="text-secondary">Lập hóa đơn để chuyển sang thanh toán. Mỗi đơn chỉ có một hóa đơn.</p>
          <button class="btn btn-success" :disabled="saving || order.status !== 'DANG_PHUC_VU'" @click="createInvoice">Lập hóa đơn</button>
        </template>
        <template v-else-if="paid && receipt">
          <h2 class="h5 text-success">Đã thanh toán</h2>
          <dl class="mb-3">
            <div class="d-flex justify-content-between"><dt class="fw-normal">Giao dịch</dt><dd class="mb-1">#{{ receipt.id }}</dd></div>
            <div class="d-flex justify-content-between"><dt class="fw-normal">Phương thức</dt><dd class="mb-1">{{ methodName(receipt.method_id) }}</dd></div>
            <div class="d-flex justify-content-between"><dt class="fw-normal">Số tiền</dt><dd class="mb-1">{{ money(receipt.amount) }}</dd></div>
            <div v-if="local" class="d-flex justify-content-between"><dt class="fw-normal">Khách đưa</dt><dd class="mb-1">{{ money(local.received) }}</dd></div>
            <div v-if="local" class="d-flex justify-content-between"><dt class="fw-normal">Tiền thừa</dt><dd class="mb-1">{{ money(local.change) }}</dd></div>
            <div v-if="receipt.note" class="d-flex justify-content-between"><dt class="fw-normal">Ghi chú</dt><dd class="mb-1">{{ receipt.note }}</dd></div>
            <div class="d-flex justify-content-between"><dt class="fw-normal">Thời điểm</dt><dd class="mb-1">{{ dateTime(receipt.paid_at) }}</dd></div>
          </dl>
          <RouterLink to="/sales" class="btn btn-success">Về sơ đồ bàn</RouterLink>
        </template>
        <form v-else @submit.prevent="submit" novalidate>
          <h2 class="h5">Thanh toán hóa đơn</h2>
          <label class="form-label small mb-1" for="method">Phương thức (chọn một)</label>
          <select id="method" v-model="form.method_id" class="form-select mb-3">
            <option v-for="m in methods" :key="m.id" :value="m.id">{{ m.name }}{{ m.is_online ? ' (trực tuyến)' : '' }}</option>
          </select>
          <template v-if="method && !method.is_online">
            <label class="form-label small mb-1" for="cash">Tiền khách đưa (đ), chỉ để tính tiền thừa</label>
            <input id="cash" v-model="form.cash_received" type="number" min="0" step="1000" class="form-control mb-2" :class="{ 'is-invalid': error }">
            <div class="mb-3">Tiền thừa: <b>{{ change === null ? '—' : change < 0 ? 'Chưa đủ' : money(change) }}</b></div>
          </template>
          <label class="form-label small mb-1" for="pnote">Ghi chú giao dịch (không bắt buộc)</label>
          <input id="pnote" v-model="form.note" maxlength="255" class="form-control mb-3" placeholder="Ví dụ: mã giao dịch 123456">
          <div v-if="error" class="alert alert-danger py-2" role="alert">{{ error }}</div>
          <button class="btn btn-success" :disabled="saving">Xác nhận thanh toán {{ money(total) }}</button>
        </form>
      </div></section>
    </div>
    <div v-else class="text-center py-5 text-secondary">Không tìm thấy đơn hàng. <RouterLink to="/invoices">Quay lại hóa đơn</RouterLink></div>
  </Layout>
</template>
