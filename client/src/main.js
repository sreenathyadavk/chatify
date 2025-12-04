import { createApp } from 'vue'
import { createPinia } from 'pinia'
import './style.css'
import App from './App.vue'
import router from './router'

import axios from 'axios'
import { useAuthStore } from './stores/auth'

const app = createApp(App)
const pinia = createPinia()
app.use(pinia)
app.use(router)

const authStore = useAuthStore()

axios.interceptors.response.use(
    response => response,
    async error => {
        const originalRequest = error.config
        if (error.response.status === 401 && !originalRequest._retry) {
            originalRequest._retry = true
            try {
                const user = JSON.parse(localStorage.getItem('user'))
                if (user && user.refreshToken) {
                    const response = await axios.post('/api/auth/refresh', {
                        refreshToken: user.refreshToken
                    })

                    if (response.data.accessToken) {
                        user.token = response.data.accessToken
                        localStorage.setItem('user', JSON.stringify(user))
                        authStore.user = user

                        // Update Authorization header
                        originalRequest.headers['Authorization'] = 'Bearer ' + user.token
                        return axios(originalRequest)
                    }
                }
            } catch (e) {
                console.error("Session expired or refresh failed", e)
                authStore.logout()
                router.push('/login')
            }
        }
        return Promise.reject(error)
    }
)

app.mount('#app')
