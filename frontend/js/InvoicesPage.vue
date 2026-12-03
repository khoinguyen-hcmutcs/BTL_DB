<script setup>
import { computed, onMounted, ref } from 'vue'
import { useRouter } from 'vue-router'
import { api } from './api.js'
import Layout from './Layout.vue'
import { state, byId, money, dateTime, fail } from './state.js'

const router = useRouter()
const invoices = ref([])
const openOrders = ref([])
const status = ref('')
const statuses = { CHUA_THANH_TOAN: 'Chưa thanh toán', DA_THANH_TOAN: 'Đã thanh toán' }

const rows = computed(() => invoices.value.filter(i => !status.value || i.status === status.value))
const pending = computed(() => openOrders.value.filter(o => !invoices.value.some(i => i.order_id === o.id)))
const tableNames = o => o.table_ids.map(id => byId(state.tables, id)?.name ?? `#${id}`).join(', ')
const total = o => o.items.reduce((s, i) => s + i.quantity * i.unit_price, 0)
const pay = orderId => router.push({ name: 'payment', query: { order_id: orderId } })

async function load() {
  try {
    const [inv, orders] = await Promise.all([api.invoices.list(), api.orders.list({ status: 'DANG_PHUC_VU' })])
    invoices.value = inv
    openOrders.value = orders.filter(o => o.status === 'DANG_PHUC_VU')
  } catch (err) { fail(err, router) }
}
onMounted(load)
</script>

<template>
  <Layout description="Đơn đang phục vụ chờ lập hóa đơn và danh sách hóa đơn đã lập.">
    <section class="card card-body mb-4">
      <h2 class="h5">Đơn chưa lập hóa đơn</h2>
      <div v-if="!pending.length" class="text-secondary">Không có đơn nào đang chờ.</div>
      <div v-for="o in pending" :key="o.id" class="d-flex flex-wrap justify-content-between align-items-center gap-2 border-top py-2">
        <span>Đơn #{{ o.id }} · {{ tableNames(o) }} · <b>{{ money(total(o)) }}</b></span>
        <button class="btn btn-sm btn-success" @click="pay(o.id)">Lập hóa đơn và thanh toán</button>
      </div>
    </section>

    <section class="card">
      <div class="card-body d-flex flex-wrap gap-2 align-items-center">
        <h2 class="h5 mb-0 me-auto">Hóa đơn</h2>
        <select v-model="status" class="form-select w-auto" aria-label="Lọc trạng thái">
          <option value="">Mọi trạng thái</option>
          <option v-for="(label, key) in statuses" :key="key" :value="key">{{ label }}</option>
        </select>
      </div>
      <div class="table-responsive">
        <table class="table align-middle mb-0">
          <thead><tr><th>Đơn</th><th>Lập lúc</th><th>Tổng tiền</th><th>Trạng thái</th><th></th></tr></thead>
          <tbody>
            <tr v-for="i in rows" :key="i.order_id">
              <td>#{{ i.order_id }}</td><td>{{ dateTime(i.created_at) }}</td><td>{{ money(i.total) }}</td>
              <td><span class="badge" :class="i.status === 'CHUA_THANH_TOAN' ? 'text-bg-warning' : 'text-bg-success'">{{ statuses[i.status] ?? i.status }}</span></td>
              <td class="text-end"><button class="btn btn-sm btn-outline-secondary" @click="pay(i.order_id)">{{ i.status === 'CHUA_THANH_TOAN' ? 'Thanh toán' : 'Xem' }}</button></td>
            </tr>
          </tbody>
        </table>
        <div v-if="!rows.length" class="text-center py-5 text-secondary">Chưa có hóa đơn.</div>
      </div>
    </section>
  </Layout>
</template>
