import { defineConfig } from 'vite'
import vue from '@vitejs/plugin-vue'

// https://vitejs.dev/config/
export default defineConfig({
    plugins: [vue()],
    server: {
        port: 5173,
        proxy: {
            '/api': {
                target: 'http://localhost:4000', // Backend on Docker Host Port
                changeOrigin: true,
                rewrite: (path) => path.replace(/^\/api/, '')
            },
            '/ws': {
                target: 'http://localhost:4000', // Backend on Docker Host Port
                ws: true,
                changeOrigin: true
            }
        }
    },
    define: {
        global: 'window'
    }
})
