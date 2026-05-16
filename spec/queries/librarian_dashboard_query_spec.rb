# frozen_string_literal: true

require "rails_helper"

RSpec.describe LibrarianDashboardQuery do
  subject(:result) { described_class.new.call }

  let(:member_a) { create(:user, :member) }
  let(:member_b) { create(:user, :member) }

  describe "#call" do
    context "with no data" do
      it "returns zero counts and empty lists" do
        expect(result[:total_books]).to eq(0)
        expect(result[:total_copies]).to eq(0)
        expect(result[:total_borrowed]).to eq(0)
        expect(result[:books_due_today]).to be_empty
        expect(result[:members_with_overdue_books]).to be_empty
      end
    end

    context "with books and borrowings" do
      let!(:book_a) { create(:book, total_copies: 3) }
      let!(:book_b) { create(:book, total_copies: 2) }

      before do
        create(:borrowing, user: member_a, book: book_a)
        create(:borrowing, :overdue, user: member_a, book: book_b)
        create(:borrowing, :due_today, user: member_b, book: book_a)
        create(:borrowing, :returned, user: member_b, book: book_b)
      end

      it "counts total books (excluding returned borrowings)" do
        expect(result[:total_books]).to eq(2)
      end

      it "sums total_copies across all books" do
        expect(result[:total_copies]).to eq(5)
      end

      it "counts only active (not returned) borrowings" do
        expect(result[:total_borrowed]).to eq(3)
      end

      it "lists books due today with book title and member email" do
        due_today_items = result[:books_due_today]
        expect(due_today_items.length).to eq(1)
        expect(due_today_items.first[:book_title]).to eq(book_a.title)
        expect(due_today_items.first[:member_email]).to eq(member_b.email)
        expect(due_today_items.first[:borrowing_id]).to be_present
        expect(due_today_items.first[:due_date]).to be_present
      end

      it "lists members with overdue books including days_overdue" do
        overdue_items = result[:members_with_overdue_books]
        expect(overdue_items.length).to eq(1)
        expect(overdue_items.first[:book_title]).to eq(book_b.title)
        expect(overdue_items.first[:member_email]).to eq(member_a.email)
        expect(overdue_items.first[:days_overdue]).to be_a(Integer)
        expect(overdue_items.first[:days_overdue]).to be > 0
      end

      it "does not include returned borrowings in the overdue list" do
        emails = result[:members_with_overdue_books].map { |item| item[:member_email] }
        expect(emails).not_to include(member_b.email)
      end
    end

    context "with soft-deleted books" do
      let!(:active_book)  { create(:book, total_copies: 2) }
      let!(:deleted_book) { create(:book, total_copies: 3) }

      before { deleted_book.destroy }

      it "excludes soft-deleted books from the total count" do
        expect(result[:total_books]).to eq(1)
      end

      it "excludes soft-deleted books from total_copies" do
        expect(result[:total_copies]).to eq(2)
      end
    end
  end
end
