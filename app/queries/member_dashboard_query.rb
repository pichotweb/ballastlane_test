# frozen_string_literal: true

class MemberDashboardQuery
  def initialize(user)
    @user = user
  end

  def call
    borrowings = @user.borrowings.active.includes(:book)
    overdue_borrowings = borrowings.overdue

    {
      active_borrowings: serialize_borrowings(borrowings),
      overdue_borrowings: serialize_borrowings(overdue_borrowings),
      total_borrowed: @user.borrowings.count,
      total_active: borrowings.count,
      total_overdue: overdue_borrowings.count
    }
  end

  private

  def serialize_borrowings(borrowings)
    borrowings.map do |borrowing|
      {
        borrowing_id: borrowing.id,
        book_title: borrowing.book.title,
        book_author: borrowing.book.author,
        borrowed_at: borrowing.borrowed_at,
        due_date: borrowing.due_date,
        overdue: borrowing.overdue?
      }
    end
  end
end
