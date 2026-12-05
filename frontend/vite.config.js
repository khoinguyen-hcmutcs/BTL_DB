import { defineConfig } from 'vite'
import vue from '@vitejs/plugin-vue'

// base './' để bản build chạy được dù đặt ở đường dẫn con nào.
// Proxy /api sang Flask (cổng 5000) khi chạy `npm run dev:api`: cùng origin, cookie phiên hoạt động, BE không cần CORS.
export default defineConfig({
  base: './',
  plugins: [vue()],
  server: { proxy: { '/api': { target: 'http://127.0.0.1:5000', changeOrigin: true } } },
})
