# frozen_string_literal: true

class BookSerializer
  def initialize(book, current_user = nil)
    @book = book
    @current_user = current_user
  end

  def as_json
    {
      id: @book.id,
      title: @book.title,
      author: @book.author,
      genre: @book.genre,
      isbn: @book.isbn,
      total_copies: @book.total_copies,
      available_copies: @book.available_copies,
      available: @book.available?,
      created_at: @book.created_at,
      updated_at: @book.updated_at
    }
  end
end
