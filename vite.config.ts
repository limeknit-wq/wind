import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react'
import { fileURLToPath } from 'url'
import path from 'path'

// https://vite.dev/config/
export default defineConfig(() => {
  const CODEF_CLIENT_ID = '94ec8bdf-14d3-4829-9ebe-652dd896616f'
  const CODEF_CLIENT_SECRET = 'a4d63db9-35f9-4add-852f-6ed9ea71aa38'
  const codefAuthHeader = 'Basic ' + Buffer.from(`${CODEF_CLIENT_ID}:${CODEF_CLIENT_SECRET}`).toString('base64')

  const VITE_CODEF_PUBLIC_KEY = 'MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEAgrwiMl0/HV4Au2dIRdS0yfo0EnSSKdTSfVfpWKmoYcfO5PZbM2m6fecvQu9x4U4fPFWGG89RILmZZFmrHehQjkgIE5FgH4FhbltxR4SOhuWewcDGiG0RdDqGx+xtkLYC4BjbEd1/eHew5RhvJX/hViyoHjlIt/ZBeTq1zkhLfPQ7lfVgB+8ss9vIiqm69o+T8HddkOB4nWqoSvZTePYpUv0KlygR1ujyJ5oej2ie0KAFYTBOLB6ERDKTuM+d9iwOqX95cXCzYMKwFE8TnFHmllGpy1Jv/NxCOGfQv6qeSS2x768T1NMpB3UTtP5iEjvb4TebE7dynMStS+gJ9gl40wIDAQAB'

  return {
    plugins: [react()],
    resolve: {
      alias: {
        buffer: path.resolve(path.dirname(fileURLToPath(import.meta.url)), 'node_modules', 'buffer'),
      },
    },
    define: {
      'import.meta.env.VITE_CODEF_PUBLIC_KEY': JSON.stringify(VITE_CODEF_PUBLIC_KEY),
    },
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
