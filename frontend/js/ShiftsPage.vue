<script setup>
import { computed, onMounted, reactive, ref } from 'vue'
import { useRouter } from 'vue-router'
import { api } from './api.js'
import Layout from './Layout.vue'
import { state, isManager, money, dateTime, message, reloadData, fail } from './state.js'

const router = useRouter()
const shifts = ref([])
const names = ref({})
const revenue = reactive({})
const openingCash = ref('')
const error = ref('')
const saving = ref(false)

const me = computed(() => Number(state.user?.user_id))
const mine = computed(() => shifts.value.find(s => s.status === 'DANG_MO' && Number(s.employee_id) === me.value))
const rows = computed(() => shifts.value
  .filter(s => isManager() || Number(s.employee_id) === me.value)
  .sort((a, b) => b.id - a.id))
const statusText = s => s.status === 'DANG_MO' ? 'Đang mở' : s.approved_by ? 'Đã duyệt' : 'Chờ quản lý duyệt'
const who = id => names.value[id] || `Nhân viên #${id}`

async function load() {
  try {
    shifts.value = await api.shifts.list()
    if (isManager()) {
      const list = await api.employees.list()
      names.value = Object.fromEntries(list.map(e => [e.id, `${e.last_name} ${e.first_name}`]))
    }
  } catch (err) { fail(err, router) }
}

async function run(action, success) {
  saving.value = true
  try { await action(); message(success); await Promise.all([load(), reloadData()]) }
  catch (err) { fail(err, router) }
  finally { saving.value = false }
}

function openShift() {
  const cash = Number(openingCash.value)
  if (openingCash.value === '' || !Number.isFinite(cash) || cash < 0) { error.value = 'Tiền đầu ca phải là số không âm'; return }
  error.value = ''
  run(() => api.shifts.open({ opening_cash: cash }), 'Đã mở ca làm việc').then(() => { openingCash.value = '' })
}

async function showRevenue(id) {
  try { revenue[id] = (await api.reports.shiftRevenue(id)).revenue } catch (err) { fail(err, router) }
}
onMounted(load)
</script>

<template>
  <Layout description="Mở ca, đóng ca; quản lý xác nhận ca đã đóng và xem doanh thu từng ca.">
    <section class="card card-body mb-4">
      <h2 class="h5">Ca của tôi</h2>
      <div v-if="mine" class="d-flex flex-wrap justify-content-between align-items-center gap-2">
        <span>Ca #{{ mine.id }} mở lúc {{ dateTime(mine.opened_at) }} · Tiền đầu ca <b>{{ money(mine.opening_cash) }}</b></span>
        <button class="btn btn-warning" :disabled="saving" @click="run(() => api.shifts.close(mine.id), 'Đã đóng ca, chờ quản lý duyệt')">Đóng ca</button>
      </div>
      <form v-else class="row g-2 align-items-start" @submit.prevent="openShift" novalidate>
        <div class="col-12 col-sm-6 col-md-4">
          <label class="form-label small mb-1" for="cash">Tiền mặt đầu ca (đ)</label>
          <input id="cash" v-model="openingCash" type="number" min="0" step="1000" class="form-control" :class="{ 'is-invalid': error }" placeholder="Ví dụ 200000">
          <div class="invalid-feedback">{{ error }}</div>
        </div>
        <div class="col-auto align-self-end"><button class="btn btn-success" :disabled="saving">Mở ca</button></div>
      </form>
    </section>

    <section class="card">
      <div class="table-responsive">
        <table class="table align-middle mb-0">
          <thead><tr><th>Mã ca</th><th v-if="isManager()">Nhân viên</th><th>Mở lúc</th><th>Đóng lúc</th><th>Tiền đầu ca</th><th>Trạng thái</th><th></th></tr></thead>
          <tbody>
            <tr v-for="s in rows" :key="s.id">
              <td>#{{ s.id }}</td>
              <td v-if="isManager()">{{ who(s.employee_id) }}</td>
              <td>{{ dateTime(s.opened_at) }}</td>
              <td>{{ dateTime(s.closed_at) }}</td>
              <td>{{ money(s.opening_cash ?? 0) }}</td>
              <td><span class="badge" :class="s.status === 'DANG_MO' ? 'text-bg-success' : s.approved_by ? 'text-bg-secondary' : 'text-bg-warning'">{{ statusText(s) }}</span></td>
              <td class="text-end text-nowrap">
                <template v-if="isManager()">
                  <button v-if="s.status === 'DA_DONG' && !s.approved_by" class="btn btn-sm btn-success me-2" :disabled="saving" @click="run(() => api.shifts.approve(s.id), `Đã duyệt ca #${s.id}`)">Duyệt ca</button>
                  <button class="btn btn-sm btn-outline-secondary" @click="showRevenue(s.id)">{{ revenue[s.id] === undefined ? 'Doanh thu' : money(revenue[s.id]) }}</button>
                </template>
              </td>
            </tr>
          </tbody>
        </table>
        <div v-if="!rows.length" class="text-center py-5 text-secondary">Chưa có ca làm việc.</div>
      </div>
    </section>
  </Layout>
</template>
