# frozen_string_literal: true

class Book < ApplicationRecord
  acts_as_paranoid

  has_many :borrowings, dependent: :restrict_with_error

  validates :title, presence: true
  validates :author, presence: true
  validates :genre, presence: true
  validates :isbn, presence: true, uniqueness: true
  validates :total_copies, presence: true, numericality: { greater_than: 0 }

  scope :search_by_title,  ->(query) { where("title ILIKE ?", "%#{sanitize_sql_like(query)}%") }
  scope :search_by_author, ->(query) { where("author ILIKE ?", "%#{sanitize_sql_like(query)}%") }
  scope :search_by_genre,  ->(query) { where("genre ILIKE ?", "%#{sanitize_sql_like(query)}%") }

  def available_copies
    total_copies - active_borrowings_count
  end

  def available?
    available_copies > 0
  end

  private

  def active_borrowings_count
    borrowings.where(returned_at: nil).count
  end
end
