import { defineConfig, loadEnv } from 'vite'
import react from '@vitejs/plugin-react'
import tailwindcss from '@tailwindcss/vite'
import path from 'path'

// 统一从 .env 读取代理目标（优先级：进程环境变量 > .env > 默认值）
const proxyTarget =
  process.env.VITE_PROXY_TARGET ||
  loadEnv('development', process.cwd(), 'VITE_').VITE_PROXY_TARGET ||
  'http://localhost:8090'
const devPort =
  Number(process.env.VITE_APP_PORT || loadEnv('development', process.cwd(), 'VITE_').VITE_APP_PORT) || 3000
const devHost = process.env.VITE_APP_HOST || loadEnv('development', process.cwd(), 'VITE_').VITE_APP_HOST || '0.0.0.0'

export default defineConfig({
  plugins: [react(), tailwindcss()],
  resolve: {
    alias: {
      '@': path.resolve(__dirname, './src'),
    },
  },
  server: {
    host: devHost,
    port: devPort,
    proxy: {
      // 不要再给代理强行加 Content-Type：之前这里固定写了
      // 'application/json; charset=utf-8'，导致 multipart 上传（图片识别、文件上传）
      // 传到后端时声明成了 JSON，后端解析不出 multipart 直接 500。
      // 浏览器/axios 自己会带正确的 Content-Type（含 boundary），代理转发即可。
      '/api': {
        target: proxyTarget,
        changeOrigin: true,
      },
    },
  },
})
