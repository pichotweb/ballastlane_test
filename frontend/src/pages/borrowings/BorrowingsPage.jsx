import { useFetch } from '../../hooks/useFetch'
import { borrowingService } from '../../services/borrowingService'
import { useAuth } from '../../contexts/AuthContext'
import { LoadingSpinner } from '../../components/LoadingSpinner'
import { ErrorMessage } from '../../components/ErrorMessage'
import { Button } from '../../components/Button'
import { Badge } from '../../components/Badge'
import { useState } from 'react'

function formatDate(dateStr) {
  if (!dateStr) return '—'
  return new Date(dateStr).toLocaleDateString('en-US', { year: 'numeric', month: 'short', day: 'numeric' })
}

export function BorrowingsPage() {
  const { isLibrarian } = useAuth()
  const { data: borrowings, loading, error, refetch } = useFetch(() => borrowingService.list())

  return (
    <div className="flex flex-col gap-6">
      <h1 className="text-2xl font-semibold text-gray-900">
        {isLibrarian ? 'All Borrowings' : 'My Borrowings'}
      </h1>

      {loading && <LoadingSpinner />}
      {error && <ErrorMessage message={error} />}

      {!loading && !error && (
        <div className="overflow-x-auto bg-white rounded-xl border border-gray-200">
          <table className="w-full text-sm">
            <thead className="bg-gray-50 border-b border-gray-200">
              <tr>
                <th className="text-left px-4 py-3 font-medium text-gray-600">Book</th>
                {isLibrarian && (
                  <th className="text-left px-4 py-3 font-medium text-gray-600">Member</th>
                )}
                <th className="text-left px-4 py-3 font-medium text-gray-600">Borrowed</th>
                <th className="text-left px-4 py-3 font-medium text-gray-600">Due Date</th>
                <th className="text-left px-4 py-3 font-medium text-gray-600">Status</th>
                {isLibrarian && (
                  <th className="text-left px-4 py-3 font-medium text-gray-600">Action</th>
                )}
              </tr>
            </thead>
            <tbody className="divide-y divide-gray-100">
              {borrowings?.length === 0 && (
                <tr>
                  <td colSpan={6} className="px-4 py-8 text-center text-gray-400">
                    No borrowings found
                  </td>
                </tr>
              )}
              {borrowings?.map((borrowing) => (
                <BorrowingRow
                  key={borrowing.id}
                  borrowing={borrowing}
                  isLibrarian={isLibrarian}
                  onUpdate={refetch}
                />
              ))}
            </tbody>
          </table>
        </div>
      )}
    </div>
  )
}

function BorrowingRow({ borrowing, isLibrarian, onUpdate }) {
  const [returning, setReturning] = useState(false)

  async function handleReturn() {
    setReturning(true)
    try {
      await borrowingService.return(borrowing.id)
      onUpdate()
    } catch {
      alert('Failed to return book')
    } finally {
      setReturning(false)
    }
  }

  function statusBadge() {
    if (borrowing.returned_at) return <Badge label="Returned" variant="gray" />
    if (borrowing.overdue) return <Badge label="Overdue" variant="red" />
    return <Badge label="Active" variant="green" />
  }

  return (
    <tr className="hover:bg-gray-50 transition-colors">
      <td className="px-4 py-3 font-medium text-gray-900">
        {borrowing.book?.title || `Book #${borrowing.book_id}`}
      </td>
      {isLibrarian && (
        <td className="px-4 py-3 text-gray-600">
          {borrowing.user?.email || `User #${borrowing.user_id}`}
        </td>
      )}
      <td className="px-4 py-3 text-gray-600">{formatDate(borrowing.borrowed_at)}</td>
      <td className="px-4 py-3 text-gray-600">{formatDate(borrowing.due_date)}</td>
      <td className="px-4 py-3">{statusBadge()}</td>
      {isLibrarian && (
        <td className="px-4 py-3">
          {borrowing.active && (
            <Button variant="secondary" disabled={returning} onClick={handleReturn}>
              {returning ? '...' : 'Mark Returned'}
            </Button>
          )}
        </td>
      )}
    </tr>
  )
}
