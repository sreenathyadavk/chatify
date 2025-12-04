<template>
  <div class="flex h-screen bg-gray-900 overflow-hidden relative">
    <!-- Premium Centered Notification Modal -->
    <div v-if="toast.show" class="fixed inset-0 z-50 flex items-center justify-center bg-black/40 backdrop-blur-sm transition-opacity duration-300">
      <div class="bg-gray-800/90 backdrop-blur-xl border border-white/10 p-0 rounded-3xl shadow-2xl w-full max-w-sm transform transition-all duration-300 animate-bounce-in relative overflow-hidden group">
        <!-- Decorative Background Glow -->
        <div class="absolute top-0 left-0 w-full h-1 bg-gradient-to-r from-indigo-500 via-purple-500 to-pink-500"></div>
        <div class="absolute -top-10 -right-10 w-32 h-32 bg-purple-500/20 rounded-full blur-3xl pointer-events-none"></div>
        <div class="absolute -bottom-10 -left-10 w-32 h-32 bg-indigo-500/20 rounded-full blur-3xl pointer-events-none"></div>

        <div class="p-6 relative z-10">
          <div class="flex justify-between items-start mb-4">
            <div class="flex items-center">
              <div class="relative">
                <div class="w-12 h-12 rounded-full bg-gradient-to-br from-indigo-500 to-purple-600 flex items-center justify-center font-bold text-lg text-white shadow-lg ring-2 ring-white/10">
                  {{ toast.sender.charAt(0).toUpperCase() }}
                </div>
                <div class="absolute -bottom-1 -right-1 w-4 h-4 bg-green-500 border-2 border-gray-800 rounded-full"></div>
              </div>
              <div class="ml-3">
                <h4 class="font-bold text-white text-lg leading-tight">{{ toast.sender }}</h4>
                <p class="text-indigo-400 text-xs font-medium uppercase tracking-wider">New Message</p>
              </div>
            </div>
            <button @click="toast.show = false" class="text-gray-400 hover:text-white transition-colors p-1 rounded-full hover:bg-white/10">
              <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="2" stroke="currentColor" class="w-5 h-5">
                <path stroke-linecap="round" stroke-linejoin="round" d="M6 18L18 6M6 6l12 12" />
              </svg>
            </button>
          </div>
          
          <div class="bg-white/5 rounded-xl p-4 mb-6 border border-white/5">
            <p class="text-gray-200 text-sm leading-relaxed line-clamp-3 italic">"{{ toast.message }}"</p>
          </div>
          
          <div class="flex gap-3">
            <button @click="toast.show = false" class="flex-1 py-2.5 px-4 rounded-xl bg-gray-700/50 hover:bg-gray-700 text-gray-300 font-medium transition-all text-sm">
              Ignore
            </button>
            <button @click="openChat(toast.senderId); toast.show = false" class="flex-1 py-2.5 px-4 rounded-xl bg-gradient-to-r from-indigo-600 to-purple-600 hover:from-indigo-500 hover:to-purple-500 text-white font-bold shadow-lg shadow-indigo-500/25 transition-all transform hover:-translate-y-0.5 text-sm flex items-center justify-center gap-2">
              <span>Reply Now</span>
              <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="2" stroke="currentColor" class="w-4 h-4">
                <path stroke-linecap="round" stroke-linejoin="round" d="M6 12L3.269 3.126A59.768 59.768 0 0121.485 12 59.77 59.77 0 013.27 20.876L5.999 12zm0 0h7.5" />
              </svg>
            </button>
          </div>
        </div>
      </div>
    </div>

    <!-- Sidebar -->
    <div class="w-80 bg-gray-800/50 backdrop-blur-xl border-r border-white/5 flex flex-col">
      <!-- Sidebar Header -->
      <!-- Sidebar Header -->
      <div class="p-6 border-b border-white/5 flex justify-between items-center bg-gray-800/30">
        <h1 @click="goHome" class="text-2xl font-bold bg-gradient-to-r from-indigo-400 to-purple-400 bg-clip-text text-transparent cursor-pointer hover:opacity-80 transition-opacity">Chatify</h1>
        <div class="flex gap-2">
          <button @click="goHome" class="p-2 rounded-full hover:bg-white/5 text-gray-400 hover:text-indigo-400 transition-colors" title="Home">
            <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="1.5" stroke="currentColor" class="w-5 h-5">
              <path stroke-linecap="round" stroke-linejoin="round" d="M2.25 12l8.954-8.955c.44-.439 1.152-.439 1.591 0L21.75 12M4.5 9.75v10.125c0 .621.504 1.125 1.125 1.125H9.75v-4.875c0-.621.504-1.125 1.125-1.125h2.25c.621 0 1.125.504 1.125 1.125V21h4.125c.621 0 1.125-.504 1.125-1.125V9.75M8.25 21h8.25" />
            </svg>
          </button>
          <button @click="logout" class="p-2 rounded-full hover:bg-white/5 text-gray-400 hover:text-red-400 transition-colors" title="Logout">
            <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="1.5" stroke="currentColor" class="w-5 h-5">
              <path stroke-linecap="round" stroke-linejoin="round" d="M15.75 9V5.25A2.25 2.25 0 0013.5 3h-6a2.25 2.25 0 00-2.25 2.25v13.5A2.25 2.25 0 007.5 21h6a2.25 2.25 0 002.25-2.25V15M12 9l-3 3m0 0l3 3m-3-3h12.75" />
            </svg>
          </button>
        </div>
      </div>
      
      <!-- User List -->
      <div class="flex-1 overflow-y-auto custom-scrollbar">
        <div class="p-4">
          <h3 class="text-xs font-semibold text-gray-500 uppercase tracking-wider mb-4 px-2">Direct Messages</h3>
          <div class="space-y-1">
            <div v-for="user in users" :key="user.id" @click="selectUser(user)" 
                 class="group p-3 rounded-xl cursor-pointer transition-all duration-200 flex items-center"
                 :class="activeUser && activeUser.id === user.id ? 'bg-indigo-600/20 border border-indigo-500/30' : 'hover:bg-white/5 border border-transparent'">
              
              <div class="relative">
                <div class="w-12 h-12 rounded-full bg-gradient-to-br from-indigo-500 to-purple-500 flex items-center justify-center text-white font-bold shadow-lg text-lg">
                  {{ user.username.charAt(0).toUpperCase() }}
                </div>
                <div class="absolute bottom-0 right-0 w-3.5 h-3.5 rounded-full border-2 border-gray-800"
                     :class="user.status === 'Online' ? 'bg-green-500' : 'bg-gray-500'"></div>
              </div>
              
              <div class="ml-3 flex-1 min-w-0">
                <div class="flex justify-between items-baseline">
                  <p class="text-sm font-bold text-gray-200 truncate group-hover:text-white transition-colors">
                    {{ user.username }}
                  </p>
                  <span v-if="user.lastMessageTimestamp" class="text-[10px] text-gray-500">
                    {{ formatShortTime(user.lastMessageTimestamp) }}
                  </span>
                </div>
                <p class="text-xs text-gray-400 truncate group-hover:text-gray-300 transition-colors mt-0.5">
                  <span v-if="user.lastMessage" :class="{'font-semibold text-indigo-300': !user.read && user.lastMessageSenderId !== currentUser.id}">
                    {{ user.lastMessage }}
                  </span>
                  <span v-else class="italic opacity-50">No messages yet</span>
                </p>
              </div>
            </div>
          </div>
        </div>
      </div>
      
      <!-- Current User Profile -->
      <div class="p-4 bg-gray-800/30 border-t border-white/5">
        <div class="flex items-center">
          <div class="w-8 h-8 rounded-full bg-gradient-to-br from-pink-500 to-orange-500 flex items-center justify-center text-white font-bold text-xs">
            {{ currentUser.username.charAt(0).toUpperCase() }}
          </div>
          <div class="ml-3">
            <p class="text-sm font-medium text-white">{{ currentUser.username }}</p>
            <p class="text-xs text-green-400">Online</p>
          </div>
        </div>
      </div>
    </div>

    <!-- Chat Area -->
    <div class="flex-1 flex flex-col bg-gray-900 relative">
      <!-- Background Pattern -->
      <div class="absolute inset-0 opacity-20 pointer-events-none" 
           style="background-image: radial-gradient(#4f46e5 1px, transparent 1px); background-size: 24px 24px;"></div>

      <div v-if="activeUser" class="flex-1 flex flex-col relative z-10 min-h-0">
        <!-- Chat Header -->
        <div class="p-4 border-b border-white/5 bg-gray-900/50 backdrop-blur-md flex items-center shadow-lg shrink-0">
           <div class="w-10 h-10 rounded-full bg-gradient-to-br from-indigo-500 to-purple-500 flex items-center justify-center text-white font-bold shadow-md">
            {{ activeUser.username.charAt(0).toUpperCase() }}
          </div>
          <div class="ml-4">
            <h2 class="text-lg font-bold text-white">{{ activeUser.username }}</h2>
            <p class="text-xs flex items-center" :class="activeUser.status === 'Online' ? 'text-green-400' : 'text-gray-400'">
              <span class="w-1.5 h-1.5 rounded-full mr-1.5" :class="activeUser.status === 'Online' ? 'bg-green-400' : 'bg-gray-400'"></span>
              {{ activeUser.status || 'Offline' }}
            </p>
          </div>
        </div>

        <!-- Messages -->
        <div class="flex-1 overflow-y-auto p-6 space-y-6 custom-scrollbar" ref="messagesContainer" @scroll="handleScroll">
          <!-- Loading Indicator -->
          <div v-if="isLoadingMore" class="flex justify-center py-2">
            <div class="w-6 h-6 border-2 border-indigo-500 border-t-transparent rounded-full animate-spin"></div>
          </div>
          
          <div v-for="msg in messages" :key="msg.id" 
               class="flex group" :class="{'justify-end': msg.senderId === currentUser.id}">
            
            <div class="flex flex-col max-w-[70%]" :class="msg.senderId === currentUser.id ? 'items-end' : 'items-start'">
              <div class="px-5 py-3 rounded-2xl shadow-md text-sm leading-relaxed break-words"
                   :class="msg.senderId === currentUser.id 
                    ? 'bg-gradient-to-br from-indigo-600 to-purple-600 text-white rounded-tr-none' 
                    : 'bg-gray-800 text-gray-200 border border-white/5 rounded-tl-none'">
                {{ msg.content }}
              </div>
              <span class="text-[10px] text-gray-500 mt-1 opacity-0 group-hover:opacity-100 transition-opacity px-1">
                {{ formatTime(msg.timestamp) }}
              </span>
            </div>
          </div>
        </div>

        <!-- Input Area -->
        <div class="p-4 bg-gray-900/50 backdrop-blur-md border-t border-white/5 shrink-0 z-20">
          <form @submit.prevent="sendMessage" class="flex gap-3 max-w-4xl mx-auto">
            <div class="flex-1 relative">
              <input v-model="newMessage" type="text" placeholder="Type a message..." 
                     class="w-full bg-gray-800 border border-white/10 rounded-full px-6 py-3 text-white placeholder-gray-500 focus:outline-none focus:ring-2 focus:ring-indigo-500/50 focus:border-indigo-500 transition-all shadow-inner">
            </div>
            <button type="submit" 
                    class="bg-gradient-to-r from-indigo-500 to-purple-600 hover:from-indigo-600 hover:to-purple-700 text-white rounded-full p-3 shadow-lg shadow-indigo-500/20 transform hover:scale-105 transition-all duration-200 flex items-center justify-center disabled:opacity-50 disabled:cursor-not-allowed"
                    :disabled="!newMessage.trim()">
              <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="currentColor" class="w-5 h-5">
                <path d="M3.478 2.405a.75.75 0 00-.926.94l2.432 7.905H13.5a.75.75 0 010 1.5H4.984l-2.432 7.905a.75.75 0 00.926.94 60.519 60.519 0 0018.445-8.986.75.75 0 000-1.218A60.517 60.517 0 003.478 2.405z" />
              </svg>
            </button>
          </form>
        </div>
      </div>

      <!-- Empty State -->
      <div v-else class="flex-1 flex flex-col items-center justify-center text-center p-8 z-10">
        <div class="w-24 h-24 bg-gray-800 rounded-full flex items-center justify-center mb-6 shadow-xl border border-white/5 animate-pulse">
          <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="1.5" stroke="currentColor" class="w-12 h-12 text-indigo-500">
            <path stroke-linecap="round" stroke-linejoin="round" d="M8.625 9.75a.375.375 0 11-.75 0 .375.375 0 01.75 0zm0 0H8.25m4.125 0a.375.375 0 11-.75 0 .375.375 0 01.75 0zm0 0H12m4.125 0a.375.375 0 11-.75 0 .375.375 0 01.75 0zm0 0h-.375M21 12c0 4.556-4.03 8.25-9 8.25a9.764 9.764 0 01-2.555-.337A5.972 5.972 0 015.41 20.97a5.969 5.969 0 01-.474-.065 4.48 4.48 0 00.978-2.025c.09-.457-.133-.901-.467-1.226C3.93 16.178 3 14.189 3 12c0-4.556 4.03-8.25 9-8.25s9 3.694 9 8.25z" />
          </svg>
        </div>
        <h3 class="text-2xl font-bold text-white mb-2">Welcome to Chatify</h3>
        <p class="text-gray-400 max-w-md">Select a conversation from the sidebar to start messaging instantly with your contacts.</p>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted, computed, watch, nextTick, reactive } from 'vue'
import { useAuthStore } from '../stores/auth'
import { useChatStore } from '../stores/chat'
import { useRouter } from 'vue-router'
import axios from 'axios'
import SockJS from 'sockjs-client/dist/sockjs'
import Stomp from 'stompjs'

const authStore = useAuthStore()
const chatStore = useChatStore()
const router = useRouter()

const currentUser = computed(() => authStore.user)
const users = ref([])
const activeUser = ref(null)
const newMessage = ref('')
const messagesContainer = ref(null)
const stompClient = ref(null)
const isLoadingMore = ref(false)
const toast = reactive({
  show: false,
  message: '',
  sender: '',
  senderId: ''
})

const messages = computed(() => chatStore.messages)

onMounted(async () => {
  if (!authStore.status.loggedIn) {
    router.push('/login')
    return
  }
  await fetchUsers()
  connectWebSocket()
})

const fetchUsers = async () => {
  try {
    const response = await axios.get('/api/chat/users', {
      headers: { Authorization: 'Bearer ' + currentUser.value.token }
    })
    // Filter out current user and sort by last message timestamp
    users.value = response.data
      .filter(u => u.id !== currentUser.value.id)
      .sort((a, b) => {
        if (!a.lastMessageTimestamp) return 1
        if (!b.lastMessageTimestamp) return -1
        return new Date(b.lastMessageTimestamp) - new Date(a.lastMessageTimestamp)
      })
  } catch (error) {
    console.error('Failed to fetch users', error)
  }
}

const selectUser = async (user) => {
  activeUser.value = user
  chatStore.setActiveUser(user)
  await chatStore.fetchHistory(currentUser.value.id, user.id)
  scrollToBottom()
}

const sendMessage = () => {
  if (!newMessage.value.trim() || !activeUser.value) return

  const message = {
    senderId: currentUser.value.id,
    receiverId: activeUser.value.id,
    content: newMessage.value,
    timestamp: new Date().toISOString()
  }

  stompClient.value.send("/app/chat", {}, JSON.stringify(message))
  chatStore.addMessage(message)
  
  // Update last message for active user in list
  const userIndex = users.value.findIndex(u => u.id === activeUser.value.id)
  if (userIndex !== -1) {
    users.value[userIndex].lastMessage = message.content
    users.value[userIndex].lastMessageTimestamp = message.timestamp
    // Move to top
    const user = users.value.splice(userIndex, 1)[0]
    users.value.unshift(user)
  }
  
  newMessage.value = ''
  scrollToBottom()
}

const connectWebSocket = () => {
  // Use relative URL to allow proxying via Vite (dev) or Nginx (prod)
  const socket = new SockJS('/ws')
  stompClient.value = Stomp.over(socket)
  stompClient.value.connect({ 'Authorization': 'Bearer ' + currentUser.value.token }, (frame) => {
    console.log('Connected: ' + frame)
    
    // Subscribe to private messages
    stompClient.value.subscribe('/user/' + currentUser.value.id + '/queue/messages', (messageOutput) => {
      const message = JSON.parse(messageOutput.body)
      
      // Update last message in sidebar
      const senderIndex = users.value.findIndex(u => u.id === message.senderId)
      if (senderIndex !== -1) {
        users.value[senderIndex].lastMessage = message.content
        users.value[senderIndex].lastMessageTimestamp = message.timestamp
        // Move to top
        const user = users.value.splice(senderIndex, 1)[0]
        users.value.unshift(user)
        
        // Show toast if not active user
        if (!activeUser.value || activeUser.value.id !== message.senderId) {
          showToast(user.username, message.content, message.senderId)
        }
      }

      if (activeUser.value && (message.senderId === activeUser.value.id || message.receiverId === activeUser.value.id)) {
        chatStore.addMessage(message)
        scrollToBottom()
      }
    })
    
    // Subscribe to public presence events
    stompClient.value.subscribe('/topic/public', (payload) => {
        const event = JSON.parse(payload.body)
        if (event.type === 'JOIN') {
            const user = users.value.find(u => u.username === event.username)
            if (user) {
                user.status = 'Online'
            } else if (event.username !== currentUser.value.username) {
                users.value.push({
                    id: event.id,
                    username: event.username,
                    email: event.email,
                    status: 'Online',
                    lastMessage: null,
                    lastMessageTimestamp: null
                })
            }
        } else if (event.type === 'LEAVE') {
            const user = users.value.find(u => u.username === event.username)
            if (user) user.status = 'Offline'
        }
    })
  })
}

const showToast = (sender, message, senderId) => {
  toast.sender = sender
  toast.message = message
  toast.senderId = senderId
  toast.show = true
  setTimeout(() => {
    toast.show = false
  }, 5000) // Increased duration for better visibility
}

const openChat = (userId) => {
  const user = users.value.find(u => u.id === userId)
  if (user) {
    selectUser(user)
  }
}

const goHome = () => {
  activeUser.value = null
  chatStore.setActiveUser(null)
}

const logout = () => {
  authStore.logout()
  if (stompClient.value) stompClient.value.disconnect()
  router.push('/login')
}

const formatTime = (timestamp) => {
  if (!timestamp) return ''
  return new Date(timestamp).toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' })
}

const formatShortTime = (timestamp) => {
  if (!timestamp) return ''
  const date = new Date(timestamp)
  const now = new Date()
  if (date.toDateString() === now.toDateString()) {
    return date.toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' })
  }
  return date.toLocaleDateString()
}

const scrollToBottom = () => {
  nextTick(() => {
    if (messagesContainer.value) {
      messagesContainer.value.scrollTop = messagesContainer.value.scrollHeight
    }
  })
}

const handleScroll = async () => {
  if (!messagesContainer.value) return
  
  if (messagesContainer.value.scrollTop === 0 && !isLoadingMore.value && chatStore.currentPage < chatStore.totalPages - 1) {
    isLoadingMore.value = true
    const oldHeight = messagesContainer.value.scrollHeight
    
    await chatStore.fetchHistory(currentUser.value.id, activeUser.value.id, chatStore.currentPage + 1)
    
    nextTick(() => {
      const newHeight = messagesContainer.value.scrollHeight
      messagesContainer.value.scrollTop = newHeight - oldHeight
      isLoadingMore.value = false
    })
  }
}

watch(() => chatStore.messages.length, (newLen, oldLen) => {
  if (newLen > 0 && oldLen === 0) {
      scrollToBottom()
  }
})
</script>
