import { defineConfig, loadEnv } from 'vite'
import react from '@vitejs/plugin-react'

// https://vite.dev/config/
export default defineConfig(({ mode }) => {
  const env = loadEnv(mode, process.cwd(), '')
  const codefAuthHeader = env.CODEF_CLIENT_ID && env.CODEF_CLIENT_SECRET
    ? 'Basic ' + Buffer.from(`${env.CODEF_CLIENT_ID}:${env.CODEF_CLIENT_SECRET}`).toString('base64')
    : null

  return {
    plugins: [react()],
    server: {
      proxy: {
        '/api': {
          target: 'http://localhost:8080',
          changeOrigin: true,
        },
        '/codef-oauth': {
          target: 'https://oauth.codef.io',
          changeOrigin: true,
          rewrite: (path) => path.replace(/^\/codef-oauth/, ''),
          configure: (proxy) => {
            proxy.on('proxyReq', (proxyReq) => {
              if (codefAuthHeader) proxyReq.setHeader('Authorization', codefAuthHeader)
            })
          },
        },
        '/codef-api': {
          target: 'https://development.codef.io',
          changeOrigin: true,
          rewrite: (path) => path.replace(/^\/codef-api/, ''),
        },
      },
    },
  }
})
