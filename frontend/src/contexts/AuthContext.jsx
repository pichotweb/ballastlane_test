import { createContext, useContext, useState, useCallback } from 'react'
import { authService } from '../services/authService'

const AuthContext = createContext(null)

export function AuthProvider({ children }) {
  const [currentUser, setCurrentUser] = useState(() => {
    const stored = localStorage.getItem('current_user')
    return stored ? JSON.parse(stored) : null
  })

  const login = useCallback(async (email, password) => {
    const data = await authService.login(email, password)
    localStorage.setItem('auth_token', data.token)
    localStorage.setItem('current_user', JSON.stringify(data.user))
    setCurrentUser(data.user)
    return data.user
  }, [])

  const register = useCallback(async (email, password, passwordConfirmation) => {
    const data = await authService.register(email, password, passwordConfirmation)
    localStorage.setItem('auth_token', data.token)
    localStorage.setItem('current_user', JSON.stringify(data.user))
    setCurrentUser(data.user)
    return data.user
  }, [])

  const logout = useCallback(async () => {
    try {
      await authService.logout()
    } finally {
      localStorage.removeItem('auth_token')
      localStorage.removeItem('current_user')
      setCurrentUser(null)
    }
  }, [])

  const isLibrarian = currentUser?.role === 'librarian'
  const isMember = currentUser?.role === 'member'

  return (
    <AuthContext.Provider value={{ currentUser, login, register, logout, isLibrarian, isMember }}>
      {children}
    </AuthContext.Provider>
  )
}

export function useAuth() {
  const context = useContext(AuthContext)
  if (!context) throw new Error('useAuth must be used within AuthProvider')
  return context
}
