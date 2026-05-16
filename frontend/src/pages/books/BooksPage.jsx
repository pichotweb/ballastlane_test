import { useState } from 'react'
import { Link } from 'react-router-dom'
import { useFetch } from '../../hooks/useFetch'
import { bookService } from '../../services/bookService'
import { useAuth } from '../../contexts/AuthContext'
import { LoadingSpinner } from '../../components/LoadingSpinner'
import { ErrorMessage } from '../../components/ErrorMessage'
import { Button } from '../../components/Button'
import { Badge } from '../../components/Badge'
import { Input, Select } from '../../components/FormField'
import { BookFormModal } from './BookFormModal'

const SEARCH_OPTIONS = [
  { value: 'title', label: 'Title' },
  { value: 'author', label: 'Author' },
  { value: 'genre', label: 'Genre' },
]

export function BooksPage() {
  const { isLibrarian } = useAuth()
  const [search, setSearch] = useState({ searchBy: 'title', query: '' })
  const [appliedSearch, setAppliedSearch] = useState({})
  const [showCreateModal, setShowCreateModal] = useState(false)

  const { data: books, loading, error, refetch } = useFetch(
    () => bookService.list(appliedSearch),
    [JSON.stringify(appliedSearch)]
  )

  function handleSearch(event) {
    event.preventDefault()
    setAppliedSearch({ ...search })
  }

  function handleClear() {
    setSearch({ searchBy: 'title', query: '' })
    setAppliedSearch({})
  }

  return (
    <div className="flex flex-col gap-6">
      <div className="flex justify-between items-center">
        <h1 className="text-2xl font-semibold text-gray-900">Books</h1>
        {isLibrarian && (
          <Button onClick={() => setShowCreateModal(true)}>+ Add Book</Button>
        )}
      </div>

      <form onSubmit={handleSearch} className="flex gap-3 bg-white p-4 rounded-xl border border-gray-200">
        <Select
          value={search.searchBy}
          onChange={(e) => setSearch((s) => ({ ...s, searchBy: e.target.value }))}
          className="w-36"
        >
          {SEARCH_OPTIONS.map((option) => (
            <option key={option.value} value={option.value}>{option.label}</option>
          ))}
        </Select>
        <Input
          placeholder={`Search by ${SEARCH_OPTIONS.find((o) => o.value === search.searchBy)?.label.toLowerCase()}...`}
          value={search.query}
          onChange={(e) => setSearch((s) => ({ ...s, query: e.target.value }))}
          className="flex-1"
        />
        <Button type="submit">Search</Button>
        <Button type="button" variant="secondary" onClick={handleClear}>Clear</Button>
      </form>

      {loading && <LoadingSpinner />}
      {error && <ErrorMessage message={error} />}

      {!loading && !error && (
        <div className="overflow-x-auto bg-white rounded-xl border border-gray-200">
          <table className="w-full text-sm">
            <thead className="bg-gray-50 border-b border-gray-200">
              <tr>
                <th className="text-left px-4 py-3 font-medium text-gray-600">Title</th>
                <th className="text-left px-4 py-3 font-medium text-gray-600">Author</th>
                <th className="text-left px-4 py-3 font-medium text-gray-600">Genre</th>
                <th className="text-left px-4 py-3 font-medium text-gray-600">Available</th>
                <th className="text-left px-4 py-3 font-medium text-gray-600">Actions</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-gray-100">
              {books?.length === 0 && (
                <tr>
                  <td colSpan={5} className="px-4 py-8 text-center text-gray-400">No books found</td>
                </tr>
              )}
              {books?.map((book) => (
                <BookRow key={book.id} book={book} isLibrarian={isLibrarian} onUpdate={refetch} />
              ))}
            </tbody>
          </table>
        </div>
      )}

      {showCreateModal && (
        <BookFormModal
          onClose={() => setShowCreateModal(false)}
          onSave={() => { setShowCreateModal(false); refetch() }}
        />
      )}
    </div>
  )
}

function BookRow({ book, isLibrarian, onUpdate }) {
  const [showEditModal, setShowEditModal] = useState(false)
  const [deleting, setDeleting] = useState(false)

  async function handleDelete() {
    if (!window.confirm(`Delete "${book.title}"?`)) return
    setDeleting(true)
    try {
      await bookService.delete(book.id)
      onUpdate()
    } catch {
      alert('Failed to delete book')
    } finally {
      setDeleting(false)
    }
  }

  return (
    <>
      <tr className="hover:bg-gray-50 transition-colors">
        <td className="px-4 py-3 font-medium text-gray-900">{book.title}</td>
        <td className="px-4 py-3 text-gray-600">{book.author}</td>
        <td className="px-4 py-3 text-gray-600">{book.genre}</td>
        <td className="px-4 py-3">
          <Badge
            label={`${book.available_copies} / ${book.total_copies}`}
            variant={book.available ? 'green' : 'red'}
          />
        </td>
        <td className="px-4 py-3">
          <div className="flex gap-2">
            {isLibrarian ? (
              <>
                <Button variant="secondary" onClick={() => setShowEditModal(true)}>Edit</Button>
                <Button variant="danger" disabled={deleting} onClick={handleDelete}>
                  {deleting ? '...' : 'Delete'}
                </Button>
              </>
            ) : (
              <Link to={`/books/${book.id}`}>
                <Button variant="secondary">Details</Button>
              </Link>
            )}
          </div>
        </td>
      </tr>

      {showEditModal && (
        <BookFormModal
          book={book}
          onClose={() => setShowEditModal(false)}
          onSave={() => { setShowEditModal(false); onUpdate() }}
        />
      )}
    </>
  )
}
