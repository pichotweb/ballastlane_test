# frozen_string_literal: true

class Borrowing < ApplicationRecord
  acts_as_paranoid

  belongs_to :user, -> { with_deleted }
  belongs_to :book, -> { with_deleted }

  validates :borrowed_at, presence: true
  validates :due_date, presence: true

  scope :active,    -> { where(returned_at: nil) }
  scope :returned,  -> { where.not(returned_at: nil) }
  scope :overdue,   -> { active.where("due_date < ?", Time.current) }
  scope :due_today, -> { active.where(due_date: Time.current.beginning_of_day..Time.current.end_of_day) }

  def active?
    returned_at.nil?
  end

  def overdue?
    active? && due_date < Time.current
  end

  def returned?
    returned_at.present?
  end
end
