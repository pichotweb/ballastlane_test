import { api } from './api'

export const authService = {
  async register(email, password, passwordConfirmation) {
    return api.post('/auth/register', {
      user: { email, password, password_confirmation: passwordConfirmation },
    })
  },

  async login(email, password) {
    return api.post('/auth/login', {
      user: { email, password },
    })
  },

  async logout() {
    return api.delete('/auth/logout')
  },
}
