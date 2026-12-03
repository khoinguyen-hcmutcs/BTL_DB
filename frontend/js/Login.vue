<script setup>
import { reactive, ref } from 'vue'
import { useRouter } from 'vue-router'
import { api } from './api.js'
import { state, reloadData, errorMessage, loadUser, home } from './state.js'

const router = useRouter()
const form = reactive({ employee_id: '', password: '' })
const error = ref('')
const saving = ref(false)

async function login() {
  error.value = ''
  const id = Number(form.employee_id)
  if (!Number.isInteger(id) || id < 1) { error.value = 'Mã nhân viên phải là số nguyên dương'; return }
  saving.value = true
  try {
    await api.auth.login({ employee_id: id, password: form.password })
    const user = await loadUser()
    await reloadData()
    state.user = user
    await router.replace(home())
  } catch (err) {
    error.value = errorMessage(err)
    if (err.status !== 0) form.password = ''
  } finally {
    saving.value = false
  }
}
</script>

<template>
  <main class="min-vh-100 d-flex align-items-center justify-content-center p-3">
    <section class="card login-box w-100">
      <h1 class="h5 brand-bg text-white p-3 mb-0 rounded-top">Restaurant POS – Đăng nhập</h1>
      <div class="card-body p-4">
        <form class="d-grid gap-3" @submit.prevent="login" novalidate>
          <div><label for="employee_id" class="form-label">Mã nhân viên</label><input v-model="form.employee_id" id="employee_id" class="form-control" type="number" min="1" step="1" inputmode="numeric" autocomplete="username" required placeholder="Ví dụ 1"></div>
          <div><label for="password" class="form-label">Mật khẩu</label><input v-model="form.password" id="password" class="form-control" type="password" autocomplete="current-password" maxlength="128" required></div>
          <div v-if="error" class="alert alert-danger mb-0" role="alert">{{ error }}</div>
          <button class="btn btn-success" :disabled="saving">Đăng nhập</button>
        </form>
      </div>
    </section>
  </main>
</template>
