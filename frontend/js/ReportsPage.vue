<script setup>
import { computed, onMounted, reactive, ref } from 'vue'
import { useRouter } from 'vue-router'
import { api } from './api.js'
import Layout from './Layout.vue'
import { money, dateTime, fail } from './state.js'

const router = useRouter()
const ymd = d => new Date(d.getTime() - d.getTimezoneOffset() * 60000).toISOString().slice(0, 10)
const range = reactive({ from: ymd(new Date(Date.now() - 6 * 86400000)), to: ymd(new Date()) })
const days = ref([])
const payments = ref([])
const methods = ref([])
const rangeError = ref('')
const maxRevenue = computed(() => Math.max(1, ...days.value.map(d => d.revenue)))
const sumRevenue = computed(() => days.value.reduce((s, d) => s + d.revenue, 0))
const methodName = id => methods.value.find(m => m.id === id)?.name ?? `#${id}`

async function load() {
  if (!range.from || !range.to) { rangeError.value = 'Hãy chọn đủ ngày bắt đầu và kết thúc'; return }
  if (range.from > range.to) { rangeError.value = 'Ngày bắt đầu phải trước hoặc bằng ngày kết thúc'; return }
  rangeError.value = ''
  try {
    ;[days.value, payments.value] = await Promise.all([api.reports.revenue({ ...range }), api.payments.list({ ...range })])
  } catch (err) { if (err.status === 400) rangeError.value = err.message; else fail(err, router) }
}

const shifts = ref([])
const shiftId = ref('')
const shiftRevenue = ref(null)
async function loadShiftRevenue() {
  if (!shiftId.value) { shiftRevenue.value = null; return }
  try { shiftRevenue.value = (await api.reports.shiftRevenue(shiftId.value)).revenue } catch (err) { fail(err, router) }
}

onMounted(async () => {
  try {
    ;[methods.value, shifts.value] = await Promise.all([api.paymentMethods.list(), api.shifts.list()])
    shifts.value.sort((a, b) => b.id - a.id)
  } catch (err) { fail(err, router) }
  await load()
})
</script>

<template>
  <Layout description="Doanh thu theo ngày, theo ca và nhật ký thanh toán (chỉ đọc).">
    <section class="card card-body mb-4">
      <h2 class="h5">Doanh thu theo ngày</h2>
      <form class="row g-2 mb-2" @submit.prevent="load" novalidate>
        <div class="col-6 col-md-3"><input v-model="range.from" type="date" class="form-control" :class="{ 'is-invalid': rangeError }" aria-label="Từ ngày"></div>
        <div class="col-6 col-md-3"><input v-model="range.to" type="date" class="form-control" :class="{ 'is-invalid': rangeError }" aria-label="Đến ngày"></div>
        <div class="col-auto"><button class="btn btn-success">Xem báo cáo</button></div>
      </form>
      <div v-if="rangeError" class="alert alert-danger py-2" role="alert">{{ rangeError }}</div>
      <div v-for="d in days" :key="d.date" class="d-flex align-items-center gap-2 mb-1">
        <span class="text-nowrap" style="width:90px">{{ d.date }}</span>
        <div class="flex-grow-1 bg-light rounded"><div class="rounded" style="height:18px;background:#176c61" :style="{ width: (d.revenue / maxRevenue * 100) + '%' }"></div></div>
        <span class="text-end text-nowrap" style="width:110px">{{ money(d.revenue) }}</span>
      </div>
      <div v-if="!days.length && !rangeError" class="text-secondary">Không có doanh thu trong khoảng này.</div>
      <div v-else-if="days.length" class="mt-2 fw-bold">Tổng: {{ money(sumRevenue) }}</div>
    </section>

    <section class="card card-body mb-4">
      <h2 class="h5">Doanh thu theo ca</h2>
      <div class="d-flex flex-wrap gap-2 align-items-center">
        <select v-model="shiftId" class="form-select w-auto" aria-label="Chọn ca" @change="loadShiftRevenue">
          <option value="">Chọn ca</option>
          <option v-for="s in shifts" :key="s.id" :value="s.id">Ca #{{ s.id }} · {{ dateTime(s.opened_at) }}</option>
        </select>
        <b v-if="shiftRevenue !== null">{{ money(shiftRevenue) }}</b>
      </div>
    </section>

    <section class="card">
      <div class="card-body pb-0"><h2 class="h5">Nhật ký thanh toán trong khoảng ngày đã chọn</h2></div>
      <div class="table-responsive"><table class="table align-middle mb-0">
        <thead><tr><th>Mã</th><th>Đơn</th><th>Thời điểm</th><th>Phương thức</th><th class="text-end">Số tiền</th><th>Trạng thái</th><th>Ghi chú</th></tr></thead>
        <tbody><tr v-for="p in payments" :key="p.id"><td>#{{ p.id }}</td><td>#{{ p.invoice_order_id }}</td><td>{{ dateTime(p.paid_at) }}</td><td>{{ methodName(p.method_id) }}</td><td class="text-end">{{ money(p.amount) }}</td><td>{{ p.status }}</td><td>{{ p.note || '—' }}</td></tr></tbody>
      </table><div v-if="!payments.length" class="text-center py-4 text-secondary">Chưa có giao dịch.</div></div>
    </section>
  </Layout>
</template>
