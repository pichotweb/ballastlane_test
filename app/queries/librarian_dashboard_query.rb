# frozen_string_literal: true

class LibrarianDashboardQuery
  def call
    {
      total_books: Book.count,
      total_copies: Book.sum(:total_copies),
      total_borrowed: Borrowing.active.count,
      books_due_today: books_due_today,
      members_with_overdue_books: members_with_overdue_books
    }
  end

  private

  def books_due_today
    Borrowing.due_today.includes(:book, :user).map do |borrowing|
      {
        borrowing_id: borrowing.id,
        book_title: borrowing.book.title,
        member_email: borrowing.user.email,
        due_date: borrowing.due_date
      }
    end
  end

  def members_with_overdue_books
    Borrowing.overdue.includes(:book, :user).map do |borrowing|
      {
        borrowing_id: borrowing.id,
        book_title: borrowing.book.title,
        member_email: borrowing.user.email,
        due_date: borrowing.due_date,
        days_overdue: ((Time.current - borrowing.due_date) / 1.day).ceil
      }
    end
  end
end
