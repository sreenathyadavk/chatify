import { defineStore } from 'pinia'
import axios from 'axios'

const API_URL = '/api/chat/'

export const useChatStore = defineStore('chat', {
    state: () => ({
        messages: [],
        activeUser: null,
        currentPage: 0,
        totalPages: 0
    }),
    actions: {
        async fetchHistory(userId, otherUserId, page = 0, size = 20) {
            const user = JSON.parse(localStorage.getItem('user'));
            const response = await axios.get(API_URL + 'history/' + userId + '/' + otherUserId, {
                params: { page, size },
                headers: { Authorization: 'Bearer ' + user.token }
            })

            const newMessages = response.data.content.reverse();

            if (page === 0) {
                this.messages = newMessages;
            } else {
                this.messages = [...newMessages, ...this.messages];
            }

            this.currentPage = response.data.number;
            this.totalPages = response.data.totalPages;
        },
        addMessage(message) {
            this.messages.push(message)
        },
        setActiveUser(user) {
            this.activeUser = user
            this.messages = []
            this.currentPage = 0
            this.totalPages = 0
        }
    }
})
