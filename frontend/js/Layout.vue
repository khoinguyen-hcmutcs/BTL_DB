<script setup>
import { computed } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { api } from './api.js'
import { state, isManager, dateLabel } from './state.js'
import { titles, navigationFor } from './nav.js'

defineProps({ description: { type: String, default: '' } })
const route = useRoute()
const router = useRouter()
const nav = computed(() => navigationFor())

async function logout() {
  try { await api.auth.logout() } catch { /* vẫn thoát khỏi giao diện */ }
  state.user = null
  router.replace('/login')
}
</script>

<template>
  <div v-if="state.user" class="d-flex flex-column flex-md-row min-vh-100">
    <aside class="sidebar brand-bg text-white p-3 d-flex flex-column flex-shrink-0">
      <div class="mb-4"><b>Restaurant POS</b><small class="d-block text-white-50">Quản lý nhà hàng</small></div>
      <small class="text-white-50 mb-2 d-none d-md-block">CHỨC NĂNG</small>
      <nav class="nav nav-pills flex-column gap-1" aria-label="Chức năng">
        <RouterLink v-for="(name, key) in nav" :key="key" :to="`/${key}`" replace active-class="active" class="nav-link">{{ name }}</RouterLink>
      </nav>
      <div class="mt-auto pt-3">
        <b>{{ state.user.display_name }}</b><small class="d-block text-white-50">{{ isManager() ? 'Quản lý' : 'Nhân viên' }}</small>
        <button class="btn btn-outline-light btn-sm mt-2" @click="logout">Đăng xuất</button>
      </div>
    </aside>
    <div class="workspace flex-grow-1">
      <header class="bg-white border-bottom px-3 px-lg-4 py-3 d-flex justify-content-between align-items-center gap-2">
        <span>{{ isManager() ? 'Quản lý' : 'Bán hàng' }} / <b>{{ titles[route.name] }}</b></span>
        <small class="text-secondary d-none d-sm-inline">{{ dateLabel(new Date()) }}</small>
      </header>
      <main class="p-3 p-lg-4">
        <div class="mb-4"><h1 class="h3 mb-1">{{ titles[route.name] }}</h1><p class="text-secondary small mb-0">{{ description }}</p></div>
        <div v-if="state.toast" class="alert py-2" :class="state.toastError ? 'alert-danger' : 'alert-success'" role="alert">{{ state.toast }}</div>
        <slot />
      </main>
    </div>
  </div>
</template>
