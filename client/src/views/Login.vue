<template>
  <div class="min-h-screen flex items-center justify-center bg-gradient-to-br from-indigo-500 via-purple-500 to-pink-500 p-4">
    <div class="bg-white/10 backdrop-blur-lg border border-white/20 rounded-2xl shadow-2xl p-8 w-full max-w-md transform transition-all hover:scale-[1.01]">
      <div class="text-center mb-8">
        <h2 class="text-3xl font-bold text-white mb-2">Welcome Back</h2>
        <p class="text-indigo-100">Sign in to continue to Chatify</p>
      </div>
      
      <form @submit.prevent="handleLogin" class="space-y-6">
        <div>
          <label class="block text-sm font-medium text-indigo-100 mb-1">Username</label>
          <input v-model="user.username" type="text" required 
                 class="w-full px-4 py-3 bg-white/10 border border-white/10 rounded-lg focus:ring-2 focus:ring-white/50 focus:border-transparent text-white placeholder-indigo-200 outline-none transition-all"
                 placeholder="Enter your username" />
        </div>
        
        <div>
          <label class="block text-sm font-medium text-indigo-100 mb-1">Password</label>
          <input v-model="user.password" type="password" required 
                 class="w-full px-4 py-3 bg-white/10 border border-white/10 rounded-lg focus:ring-2 focus:ring-white/50 focus:border-transparent text-white placeholder-indigo-200 outline-none transition-all"
                 placeholder="Enter your password" />
        </div>

        <div v-if="error" class="p-3 rounded-lg bg-red-500/20 border border-red-500/50 text-red-100 text-sm text-center">
          {{ error }}
        </div>

        <button type="submit" :disabled="loading"
                class="w-full py-3 px-4 bg-white text-indigo-600 font-bold rounded-lg shadow-lg hover:bg-indigo-50 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-offset-indigo-600 focus:ring-white transition-all transform hover:-translate-y-0.5 disabled:opacity-70 disabled:cursor-not-allowed">
          <span v-if="loading">Signing in...</span>
          <span v-else>Sign In</span>
        </button>
      </form>

      <div class="mt-6 text-center">
        <p class="text-indigo-100 text-sm">
          Don't have an account? 
          <router-link to="/register" class="font-bold text-white hover:text-indigo-200 transition-colors">Sign up</router-link>
        </p>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, reactive } from 'vue'
import { useAuthStore } from '../stores/auth'
import { useRouter } from 'vue-router'

const user = reactive({
  username: '',
  password: ''
})
const loading = ref(false)
const error = ref('')
const authStore = useAuthStore()
const router = useRouter()

const handleLogin = async () => {
  loading.value = true
  error.value = ''
  try {
    await authStore.login(user)
    router.push('/')
  } catch (err) {
    error.value = 'Login failed: ' + (err.response?.data?.message || err.message)
  } finally {
    loading.value = false
  }
}
</script>
