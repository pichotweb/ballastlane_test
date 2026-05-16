# frozen_string_literal: true

class BorrowingReturner
  def initialize(borrowing)
    @borrowing = borrowing
  end

  def call
    return ServiceResult.failure("This borrowing has already been returned") if @borrowing.returned?

    if @borrowing.update(returned_at: Time.current)
      ServiceResult.success(borrowing: @borrowing)
    else
      ServiceResult.failure(@borrowing.errors.full_messages.join(", "))
    end
  end
end
