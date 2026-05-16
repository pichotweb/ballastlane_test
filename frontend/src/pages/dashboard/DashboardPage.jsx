import { useFetch } from '../../hooks/useFetch'
import { dashboardService } from '../../services/dashboardService'
import { useAuth } from '../../contexts/AuthContext'
import { LoadingSpinner } from '../../components/LoadingSpinner'
import { ErrorMessage } from '../../components/ErrorMessage'
import { Badge } from '../../components/Badge'

function StatCard({ label, value }) {
  return (
    <div className="bg-white rounded-xl border border-gray-200 p-5">
      <p className="text-sm text-gray-500">{label}</p>
      <p className="text-3xl font-semibold text-gray-900 mt-1">{value}</p>
    </div>
  )
}

function formatDate(dateStr) {
  return new Date(dateStr).toLocaleDateString('en-US', { month: 'short', day: 'numeric', year: 'numeric' })
}

function LibrarianDashboard({ data }) {
  return (
    <div className="flex flex-col gap-6">
      <div className="grid grid-cols-2 sm:grid-cols-3 gap-4">
        <StatCard label="Total Books" value={data.total_books} />
        <StatCard label="Total Copies" value={data.total_copies} />
        <StatCard label="Currently Borrowed" value={data.total_borrowed} />
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
        <div className="bg-white rounded-xl border border-gray-200 p-5">
          <h2 className="font-semibold text-gray-900 mb-4">Due Today ({data.books_due_today?.length})</h2>
          {data.books_due_today?.length === 0 ? (
            <p className="text-gray-400 text-sm">No books due today</p>
          ) : (
            <ul className="flex flex-col gap-3">
              {data.books_due_today?.map((item) => (
                <li key={item.borrowing_id} className="flex justify-between text-sm">
                  <span className="font-medium text-gray-900">{item.book_title}</span>
                  <span className="text-gray-500">{item.member_email}</span>
                </li>
              ))}
            </ul>
          )}
        </div>

        <div className="bg-white rounded-xl border border-gray-200 p-5">
          <h2 className="font-semibold text-gray-900 mb-4">
            Overdue ({data.members_with_overdue_books?.length})
          </h2>
          {data.members_with_overdue_books?.length === 0 ? (
            <p className="text-gray-400 text-sm">No overdue books</p>
          ) : (
            <ul className="flex flex-col gap-3">
              {data.members_with_overdue_books?.map((item) => (
                <li key={item.borrowing_id} className="flex justify-between items-center text-sm">
                  <div>
                    <p className="font-medium text-gray-900">{item.book_title}</p>
                    <p className="text-gray-500">{item.member_email}</p>
                  </div>
                  <Badge label={`${item.days_overdue}d overdue`} variant="red" />
                </li>
              ))}
            </ul>
          )}
        </div>
      </div>
    </div>
  )
}

function BorrowingList({ items, emptyMessage }) {
  if (items?.length === 0) {
    return <p className="text-gray-400 text-sm">{emptyMessage}</p>
  }

  return (
    <ul className="flex flex-col divide-y divide-gray-100">
      {items?.map((item) => (
        <li key={item.borrowing_id} className="py-3 flex justify-between items-center text-sm">
          <div>
            <p className="font-medium text-gray-900">{item.book_title}</p>
            <p className="text-gray-500">{item.book_author}</p>
          </div>
          <span className="text-gray-500">Due {formatDate(item.due_date)}</span>
        </li>
      ))}
    </ul>
  )
}

function MemberDashboard({ data }) {
  return (
    <div className="flex flex-col gap-6">
      <div className="grid grid-cols-3 gap-4">
        <StatCard label="Total Borrowed" value={data.total_borrowed} />
        <StatCard label="Currently Active" value={data.total_active} />
        <StatCard label="Overdue" value={data.total_overdue} />
      </div>

      {data.overdue_borrowings?.length > 0 && (
        <div className="bg-white rounded-xl border border-red-200 p-5">
          <h2 className="font-semibold text-red-700 mb-4">
            Overdue Books ({data.overdue_borrowings.length})
          </h2>
          <BorrowingList items={data.overdue_borrowings} emptyMessage="" />
        </div>
      )}

      <div className="bg-white rounded-xl border border-gray-200 p-5">
        <h2 className="font-semibold text-gray-900 mb-4">Active Borrowings</h2>
        <BorrowingList items={data.active_borrowings} emptyMessage="You have no active borrowings" />
      </div>
    </div>
  )
}

export function DashboardPage() {
  const { isLibrarian, currentUser } = useAuth()
  const { data, loading, error } = useFetch(() => dashboardService.get())

  return (
    <div className="flex flex-col gap-6">
      <div>
        <h1 className="text-2xl font-semibold text-gray-900">
          {isLibrarian ? 'Librarian Dashboard' : 'My Dashboard'}
        </h1>
        <p className="text-gray-500 text-sm mt-1">Welcome back, {currentUser?.email}</p>
      </div>

      {loading && <LoadingSpinner />}
      {error && <ErrorMessage message={error} />}

      {!loading && !error && data && (
        isLibrarian
          ? <LibrarianDashboard data={data} />
          : <MemberDashboard data={data} />
      )}
    </div>
  )
}
