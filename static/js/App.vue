<script setup>
import { state } from './state.js'
</script>

<template>
  <RouterView />
  <div v-if="state.toast" class="position-fixed bottom-0 end-0 m-3 p-3 rounded shadow text-white" :class="state.toastError ? 'bg-danger' : 'bg-success'" role="status" style="z-index: 1100">{{ state.toast }}</div>
</template>
