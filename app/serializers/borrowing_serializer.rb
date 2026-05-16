# frozen_string_literal: true

class BorrowingSerializer
  def initialize(borrowing)
    @borrowing = borrowing
  end

  def as_json
    {
      id: @borrowing.id,
      user_id: @borrowing.user_id,
      book_id: @borrowing.book_id,
      borrowed_at: @borrowing.borrowed_at,
      due_date: @borrowing.due_date,
      returned_at: @borrowing.returned_at,
      active: @borrowing.active?,
      overdue: @borrowing.overdue?,
      book: book_summary,
      user: user_summary
    }
  end

  private

  def book_summary
    book = @borrowing.association(:book).loaded? && @borrowing.book
    return nil unless book

    {
      id: book.id,
      title: book.title,
      author: book.author,
      genre: book.genre
    }
  end

  def user_summary
    user = @borrowing.association(:user).loaded? && @borrowing.user
    return nil unless user

    {
      id: user.id,
      email: user.email
    }
  end
end
