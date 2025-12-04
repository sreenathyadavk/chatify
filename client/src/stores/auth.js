import { defineStore } from 'pinia'
import axios from 'axios'

const API_URL = '/api/auth/'

export const useAuthStore = defineStore('auth', {
    state: () => ({
        user: JSON.parse(localStorage.getItem('user')),
        status: { loggedIn: !!localStorage.getItem('user') }
    }),
    actions: {
        async login(user) {
            try {
                const response = await axios.post(API_URL + 'login', {
                    username: user.username,
                    password: user.password
                })
                if (response.data.token) {
                    localStorage.setItem('user', JSON.stringify(response.data))
                }
                this.user = response.data
                this.status.loggedIn = true
                return response.data
            } catch (error) {
                this.status.loggedIn = false
                throw error
            }
        },
        logout() {
            localStorage.removeItem('user')
            this.user = null
            this.status.loggedIn = false
        },
        async register(user) {
            return axios.post(API_URL + 'register', {
                username: user.username,
                email: user.email,
                password: user.password
            })
        },
        async refreshToken(token) {
            return axios.post(API_URL + 'refresh', {
                refreshToken: token
            })
        }
    }
})
