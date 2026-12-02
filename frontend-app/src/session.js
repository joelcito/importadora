import { ref } from 'vue'
import { api } from './api.js'

export const account = ref(null)
export const sessionError = ref('')

export async function loadSession () {
  try {
    account.value = (await api('session')).data
    sessionError.value = ''
  } catch (error) {
    account.value = null
    sessionError.value = [401, 403].includes(error.status) ? '' : error.message
  }
}

export async function signIn (credentials) {
  account.value = (await api('login', { method: 'POST', body: credentials })).data
  sessionError.value = ''
}

export async function signOut () {
  try {
    await api('session', { method: 'DELETE' })
  } catch (error) {
    if (error.status !== 401) throw error
  }
  account.value = null
}
