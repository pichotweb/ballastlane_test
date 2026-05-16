# frozen_string_literal: true

class CreateBorrowings < ActiveRecord::Migration[8.1]
  def change
    create_table :borrowings do |t|
      t.references :user, null: false, foreign_key: true
      t.references :book, null: false, foreign_key: true
      t.datetime :borrowed_at, null: false
      t.datetime :due_date, null: false
      t.datetime :returned_at
      t.datetime :deleted_at

      t.timestamps
    end

    add_index :borrowings, :deleted_at
    add_index :borrowings, %i[user_id book_id],
      where: "returned_at IS NULL AND deleted_at IS NULL",
      name: "idx_active_borrowings"
  end
end
