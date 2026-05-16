import { useState } from 'react'
import { bookService } from '../../services/bookService'
import { Button } from '../../components/Button'
import { FormField, Input } from '../../components/FormField'
import { ErrorMessage } from '../../components/ErrorMessage'

export function BookFormModal({ book, onClose, onSave }) {
  const isEditing = Boolean(book)
  const [form, setForm] = useState({
    title: book?.title || '',
    author: book?.author || '',
    genre: book?.genre || '',
    isbn: book?.isbn || '',
    total_copies: book?.total_copies || 1,
  })
  const [error, setError] = useState(null)
  const [saving, setSaving] = useState(false)

  function handleChange(field) {
    return (event) => setForm((prev) => ({ ...prev, [field]: event.target.value }))
  }

  async function handleSubmit(event) {
    event.preventDefault()
    setSaving(true)
    setError(null)

    try {
      if (isEditing) {
        await bookService.update(book.id, form)
      } else {
        await bookService.create(form)
      }
      onSave()
    } catch (err) {
      setError(err.message)
    } finally {
      setSaving(false)
    }
  }

  return (
    <div className="fixed inset-0 bg-black/40 flex items-center justify-center z-50 px-4">
      <div className="bg-white rounded-xl shadow-xl w-full max-w-lg p-6">
        <h2 className="text-xl font-semibold text-gray-900 mb-4">
          {isEditing ? 'Edit Book' : 'Add New Book'}
        </h2>

        <form onSubmit={handleSubmit} className="flex flex-col gap-4">
          <ErrorMessage message={error} />

          <FormField label="Title" id="title">
            <Input id="title" value={form.title} onChange={handleChange('title')} required />
          </FormField>

          <FormField label="Author" id="author">
            <Input id="author" value={form.author} onChange={handleChange('author')} required />
          </FormField>

          <FormField label="Genre" id="genre">
            <Input id="genre" value={form.genre} onChange={handleChange('genre')} required />
          </FormField>

          <FormField label="ISBN" id="isbn">
            <Input id="isbn" value={form.isbn} onChange={handleChange('isbn')} required />
          </FormField>

          <FormField label="Total Copies" id="total_copies">
            <Input
              id="total_copies"
              type="number"
              min={1}
              value={form.total_copies}
              onChange={handleChange('total_copies')}
              required
            />
          </FormField>

          <div className="flex justify-end gap-3 mt-2">
            <Button type="button" variant="secondary" onClick={onClose}>Cancel</Button>
            <Button type="submit" disabled={saving}>
              {saving ? 'Saving...' : isEditing ? 'Save Changes' : 'Create Book'}
            </Button>
          </div>
        </form>
      </div>
    </div>
  )
}
