import { useParams, useNavigate } from 'react-router-dom'
import { useState } from 'react'
import { useFetch } from '../../hooks/useFetch'
import { bookService } from '../../services/bookService'
import { borrowingService } from '../../services/borrowingService'
import { useAuth } from '../../contexts/AuthContext'
import { LoadingSpinner } from '../../components/LoadingSpinner'
import { ErrorMessage } from '../../components/ErrorMessage'
import { Button } from '../../components/Button'
import { Badge } from '../../components/Badge'

export function BookDetailPage() {
  const { id } = useParams()
  const navigate = useNavigate()
  const { isMember } = useAuth()
  const [borrowError, setBorrowError] = useState(null)
  const [borrowing, setBorrowing] = useState(false)

  const { data: book, loading, error } = useFetch(() => bookService.get(id), [id])

  async function handleBorrow() {
    setBorrowError(null)
    setBorrowing(true)
    try {
      await borrowingService.borrow(book.id)
      navigate('/borrowings')
    } catch (err) {
      setBorrowError(err.message)
    } finally {
      setBorrowing(false)
    }
  }

  if (loading) return <LoadingSpinner />
  if (error) return <ErrorMessage message={error} />
  if (!book) return null

  return (
    <div className="max-w-2xl">
      <Button variant="secondary" onClick={() => navigate(-1)} className="mb-6">
        ← Back
      </Button>

      <div className="bg-white rounded-xl border border-gray-200 p-6 flex flex-col gap-4">
        <div className="flex justify-between items-start">
          <div>
            <h1 className="text-2xl font-semibold text-gray-900">{book.title}</h1>
            <p className="text-gray-500 mt-1">{book.author}</p>
          </div>
          <Badge
            label={book.available ? 'Available' : 'Unavailable'}
            variant={book.available ? 'green' : 'red'}
          />
        </div>

        <div className="grid grid-cols-2 gap-4 text-sm">
          <div>
            <p className="text-gray-500">Genre</p>
            <p className="font-medium text-gray-900">{book.genre}</p>
          </div>
          <div>
            <p className="text-gray-500">ISBN</p>
            <p className="font-medium text-gray-900">{book.isbn}</p>
          </div>
          <div>
            <p className="text-gray-500">Total Copies</p>
            <p className="font-medium text-gray-900">{book.total_copies}</p>
          </div>
          <div>
            <p className="text-gray-500">Available</p>
            <p className="font-medium text-gray-900">{book.available_copies}</p>
          </div>
        </div>

        {borrowError && <ErrorMessage message={borrowError} />}

        {isMember && (
          <Button onClick={handleBorrow} disabled={!book.available || borrowing} className="self-start mt-2">
            {borrowing ? 'Borrowing...' : 'Borrow this book'}
          </Button>
        )}
      </div>
    </div>
  )
}
