import { api } from './api'

export const bookService = {
  list(filters = {}) {
    const params = new URLSearchParams()
    if (filters.searchBy && filters.query) {
      params.append('search_by', filters.searchBy)
      params.append('query', filters.query)
    }
    const query = params.toString()
    return api.get(`/books${query ? `?${query}` : ''}`)
  },

  get(id) {
    return api.get(`/books/${id}`)
  },

  create(bookData) {
    return api.post('/books', { book: bookData })
  },

  update(id, bookData) {
    return api.patch(`/books/${id}`, { book: bookData })
  },

  delete(id) {
    return api.delete(`/books/${id}`)
  },
}
