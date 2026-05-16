# frozen_string_literal: true

class BorrowingPolicy < ApplicationPolicy
  def index?
    true
  end

  def show?
    user.librarian? || record.user_id == user.id
  end

  def create?
    user.member?
  end

  def return?
    user.librarian?
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      if user.librarian?
        scope.all
      else
        scope.where(user_id: user.id)
      end
    end
  end
end
