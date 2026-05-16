# frozen_string_literal: true

class User < ApplicationRecord
  acts_as_paranoid

  has_secure_password

  enum :role, { librarian: 0, member: 1 }, prefix: true

  has_many :borrowings, dependent: :restrict_with_error

  validates :email, presence: true, uniqueness: { case_sensitive: false }, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :role, presence: true

  before_save { self.email = email.downcase }

  def librarian?
    role_librarian?
  end

  def member?
    role_member?
  end
end
