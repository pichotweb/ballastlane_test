import { api } from './api'

export const borrowingService = {
  list() {
    return api.get('/borrowings')
  },

  borrow(bookId) {
    return api.post('/borrowings', { borrowing: { book_id: bookId } })
  },

  return(borrowingId) {
    return api.patch(`/borrowings/${borrowingId}/return`)
  },
}
