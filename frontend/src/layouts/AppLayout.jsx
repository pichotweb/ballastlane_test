import { Link, useNavigate, Outlet } from 'react-router-dom'
import { useAuth } from '../contexts/AuthContext'
import { Button } from '../components/Button'

export function AppLayout() {
  const { currentUser, logout, isLibrarian } = useAuth()
  const navigate = useNavigate()

  async function handleLogout() {
    await logout()
    navigate('/login')
  }

  return (
    <div className="min-h-screen bg-gray-50">
      <nav className="bg-white border-b border-gray-200">
        <div className="max-w-6xl mx-auto px-4 sm:px-6">
          <div className="flex justify-between items-center h-16">
            <div className="flex items-center gap-6">
              <Link to="/dashboard" className="text-lg font-semibold text-blue-600">
                Library
              </Link>
              <Link to="/books" className="text-sm text-gray-600 hover:text-gray-900">
                Books
              </Link>
              <Link to="/borrowings" className="text-sm text-gray-600 hover:text-gray-900">
                {isLibrarian ? 'All Borrowings' : 'My Borrowings'}
              </Link>
            </div>
            <div className="flex items-center gap-4">
              <span className="text-sm text-gray-500">
                {currentUser?.email}
                <span className="ml-2 text-xs bg-blue-100 text-blue-700 px-2 py-0.5 rounded-full capitalize">
                  {currentUser?.role}
                </span>
              </span>
              <Button variant="secondary" onClick={handleLogout}>
                Logout
              </Button>
            </div>
          </div>
        </div>
      </nav>

      <main className="max-w-6xl mx-auto px-4 sm:px-6 py-8">
        <Outlet />
      </main>
    </div>
  )
}
