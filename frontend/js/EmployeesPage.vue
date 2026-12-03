<script setup>
import { onMounted, reactive, ref, watch } from 'vue'
import { useRouter } from 'vue-router'
import { api } from './api.js'
import Layout from './Layout.vue'
import { state, message, fail } from './state.js'

const router = useRouter()
const employees = ref([])
const search = ref('')
const role = ref('')
const editing = ref(null) // null: đóng, 0: thêm mới, số: sửa
const errors = reactive({})
const form = reactive({ last_name: '', first_name: '', password: '', hired_at: '', phones: '', role: 'NHAN_VIEN', management_level: '' })
const roles = { NHAN_VIEN: 'Nhân viên', QUAN_LY: 'Quản lý' }

async function load() {
  try { employees.value = await api.employees.list({ search: search.value.trim(), role: role.value }) }
  catch (err) { fail(err, router) }
}
let timer
watch([search, role], () => { clearTimeout(timer); timer = setTimeout(load, 250) })

let original = null
function openForm(e) {
  Object.keys(errors).forEach(k => delete errors[k])
  editing.value = e ? e.id : 0
  original = e
  Object.assign(form, e
    ? { last_name: e.last_name, first_name: e.first_name, password: '', hired_at: e.hired_at, phones: e.phone_numbers.join(', '), role: e.role, management_level: e.management_level ?? '' }
    : { last_name: '', first_name: '', password: '', hired_at: new Date().toISOString().slice(0, 10), phones: '', role: 'NHAN_VIEN', management_level: '' })
}

function validate() {
  Object.keys(errors).forEach(k => delete errors[k])
  if (!form.last_name.trim()) errors.last_name = 'Họ không được để trống'
  else if (form.last_name.trim().length > 50) errors.last_name = 'Họ tối đa 50 ký tự'
  if (!form.first_name.trim()) errors.first_name = 'Tên không được để trống'
  else if (form.first_name.trim().length > 50) errors.first_name = 'Tên tối đa 50 ký tự'
  if (!form.hired_at) errors.hired_at = 'Chọn ngày vào làm'
  if (editing.value === 0 && (!form.password || form.password.length > 128)) errors.password = 'Mật khẩu không được để trống và tối đa 128 ký tự'
  const phones = form.phones.split(',').map(x => x.trim()).filter(Boolean)
  if (phones.some(x => x.length > 15)) errors.phones = 'Mỗi số điện thoại tối đa 15 ký tự, cách nhau bằng dấu phẩy'
  else if (new Set(phones).size !== phones.length) errors.phones = 'Số điện thoại không được trùng nhau'
  const level = form.management_level.trim()
  if (form.role === 'QUAN_LY' && !level) errors.management_level = 'Quản lý cần có cấp quản lý (ví dụ: Chủ cửa hàng, Quản lý ca)'
  else if (level.length > 50) errors.management_level = 'Cấp quản lý tối đa 50 ký tự'
  return { ok: !Object.keys(errors).length, phones, level }
}

async function save() {
  const { ok, phones, level } = validate()
  if (!ok) return
  const manager = form.role === 'QUAN_LY'
  let body
  if (editing.value === 0) {
    body = { last_name: form.last_name.trim(), first_name: form.first_name.trim(), password: form.password, hired_at: form.hired_at, phone_numbers: phones, role: form.role, ...(manager ? { management_level: level } : {}) }
  } else { // PATCH chỉ gửi các trường thay đổi (BE chưa có API đổi mật khẩu)
    body = {}
    if (form.last_name.trim() !== original.last_name) body.last_name = form.last_name.trim()
    if (form.first_name.trim() !== original.first_name) body.first_name = form.first_name.trim()
    if (form.hired_at !== original.hired_at) body.hired_at = form.hired_at
    if (phones.join('|') !== original.phone_numbers.join('|')) body.phone_numbers = phones
    if (form.role !== original.role) body.role = form.role
    if (manager && (level !== (original.management_level ?? '') || form.role !== original.role)) body.management_level = level
    if (!Object.keys(body).length) { message('Chưa có thay đổi nào'); editing.value = null; return }
  }
  try {
    if (editing.value === 0) await api.employees.create(body); else await api.employees.update(editing.value, body)
    message(editing.value === 0 ? 'Đã thêm nhân viên' : 'Đã cập nhật nhân viên')
    editing.value = null; await load()
  } catch (err) { if (err.status === 400) errors.form = err.message; else fail(err, router) }
}

async function remove(e) {
  if (!confirm(`Xóa nhân viên ${e.last_name} ${e.first_name}?`)) return
  try { await api.employees.remove(e.id); message('Đã xóa nhân viên'); await load() }
  catch (err) { fail(err, router) }
}
onMounted(load)
</script>

<template>
  <Layout description="Thêm, sửa, xóa, tìm kiếm và lọc nhân viên theo vai trò.">
    <div class="d-flex flex-wrap gap-2 mb-3">
      <input v-model="search" class="form-control w-auto flex-grow-1" placeholder="Tìm theo họ tên" aria-label="Tìm nhân viên" style="max-width:320px">
      <select v-model="role" class="form-select w-auto" aria-label="Lọc vai trò"><option value="">Mọi vai trò</option><option v-for="(l, k) in roles" :key="k" :value="k">{{ l }}</option></select>
      <button class="btn btn-success ms-auto" @click="openForm(null)">+ Thêm nhân viên</button>
    </div>

    <form v-if="editing !== null" class="card card-body mb-3" @submit.prevent="save" novalidate>
      <h2 class="h5">{{ editing === 0 ? 'Thêm nhân viên' : `Sửa nhân viên #${editing}` }}</h2>
      <div class="row g-2">
        <div class="col-md-3"><label class="form-label small mb-1">Họ</label><input v-model="form.last_name" class="form-control" :class="{ 'is-invalid': errors.last_name }"><div class="invalid-feedback">{{ errors.last_name }}</div></div>
        <div class="col-md-3"><label class="form-label small mb-1">Tên</label><input v-model="form.first_name" class="form-control" :class="{ 'is-invalid': errors.first_name }"><div class="invalid-feedback">{{ errors.first_name }}</div></div>
        <div class="col-md-3"><label class="form-label small mb-1">Ngày vào làm</label><input v-model="form.hired_at" type="date" class="form-control" :class="{ 'is-invalid': errors.hired_at }"><div class="invalid-feedback">{{ errors.hired_at }}</div></div>
        <div class="col-md-3"><label class="form-label small mb-1">Vai trò</label><select v-model="form.role" class="form-select"><option v-for="(l, k) in roles" :key="k" :value="k">{{ l }}</option></select></div>
        <div class="col-md-6"><label class="form-label small mb-1">Số điện thoại</label><input v-model="form.phones" class="form-control" placeholder="0901234567, 0912345678" :class="{ 'is-invalid': errors.phones }"><div class="invalid-feedback">{{ errors.phones }}</div></div>
        <div v-if="form.role === 'QUAN_LY'" class="col-md-6"><label class="form-label small mb-1">Cấp quản lý</label><input v-model="form.management_level" class="form-control" maxlength="50" placeholder="Chủ cửa hàng, Quản lý ca..." :class="{ 'is-invalid': errors.management_level }"><div class="invalid-feedback">{{ errors.management_level }}</div></div>
        <div v-if="editing === 0" class="col-md-6"><label class="form-label small mb-1">Mật khẩu</label><input v-model="form.password" type="password" autocomplete="new-password" class="form-control" :class="{ 'is-invalid': errors.password }"><div class="invalid-feedback">{{ errors.password }}</div></div>
      </div>
      <div v-if="errors.form" class="alert alert-danger py-2 mt-3 mb-0" role="alert">{{ errors.form }}</div>
      <div class="mt-3 d-flex gap-2"><button class="btn btn-success">Lưu</button><button type="button" class="btn btn-outline-secondary" @click="editing = null">Hủy</button></div>
    </form>

    <section class="card"><div class="table-responsive">
      <table class="table align-middle mb-0">
        <thead><tr><th>Mã</th><th>Họ tên</th><th>Vai trò</th><th>Ngày vào làm</th><th>Điện thoại</th><th></th></tr></thead>
        <tbody><tr v-for="e in employees" :key="e.id">
          <td>#{{ e.id }}</td><td>{{ e.last_name }} {{ e.first_name }}</td>
          <td><span class="badge" :class="e.role === 'QUAN_LY' ? 'text-bg-dark' : 'text-bg-secondary'">{{ roles[e.role] }}{{ e.management_level ? ' · ' + e.management_level : '' }}</span></td>
          <td>{{ e.hired_at }}</td><td>{{ e.phone_numbers.join(', ') || '—' }}</td>
          <td class="text-end text-nowrap"><button class="btn btn-sm btn-outline-secondary me-2" @click="openForm(e)">Sửa</button><button class="btn btn-sm btn-outline-danger" :disabled="e.id === state.user.user_id" @click="remove(e)">Xóa</button></td>
        </tr></tbody>
      </table>
      <div v-if="!employees.length" class="text-center py-5 text-secondary">Không có nhân viên phù hợp.</div>
    </div></section>
  </Layout>
</template>
