# frozen_string_literal: true

class BorrowingCreator
  def initialize(user, book_id)
    @user = user
    @book_id = book_id
  end

  def call
    book = Book.find_by(id: @book_id)
    return ServiceResult.failure("Book not found") unless book

    return ServiceResult.failure("You already have an active borrowing for this book") if already_borrowed?(book)
    return ServiceResult.failure("No copies available for this book") unless book.available?

    borrowing = create_borrowing(book)
    if borrowing.persisted?
      ServiceResult.success(borrowing: borrowing)
    else
      ServiceResult.failure(borrowing.errors.full_messages.join(", "))
    end
  end

  private

  def already_borrowed?(book)
    Borrowing.active.exists?(user_id: @user.id, book_id: book.id)
  end

  def create_borrowing(book)
    now = Time.current
    Borrowing.create(
      user: @user,
      book: book,
      borrowed_at: now,
      due_date: now + 14.days
    )
  end
end
