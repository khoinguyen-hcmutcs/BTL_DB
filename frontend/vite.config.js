import { defineConfig } from 'vite'
import vue from '@vitejs/plugin-vue'

// Backend Flask chạy ở cổng 5000. Proxy /api để trình duyệt thấy cùng một origin
// (cookie phiên đăng nhập hoạt động và Backend không cần bật CORS).
export default defineConfig({
  plugins: [vue()],
  server: { proxy: { '/api': { target: 'http://localhost:5000', changeOrigin: true } } },
})
