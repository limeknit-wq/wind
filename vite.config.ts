import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react'

// https://vite.dev/config/
export default defineConfig(() => {
  // 프론트 포트 → 백엔드 포트 매핑 (5173→8080, 5174→8081, ... 5178→8085)
  const vitePort = parseInt(process.env.VITE_PORT || '5173', 10)
  const backendPort = 8080 + (vitePort - 5173)

  return {
    plugins: [react()],
    server: {
      port: vitePort,
      proxy: {
        '/api': {
          target: `http://localhost:${backendPort}`,
          changeOrigin: true,
        },
      },
    },
  }
})
