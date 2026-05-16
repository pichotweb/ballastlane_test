# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Api::V1::Dashboard", type: :request do
  describe "GET /api/v1/dashboard" do
    it "returns 401 when unauthenticated" do
      get "/api/v1/dashboard"
      expect(response).to have_http_status(:unauthorized)
    end

    context "as a librarian" do
      let(:librarian) { create(:user, :librarian) }
      let(:member_a)  { create(:user, :member) }
      let(:member_b)  { create(:user, :member) }
      let(:book_a)    { create(:book, total_copies: 3) }
      let(:book_b)    { create(:book, total_copies: 2) }
      let(:book_c)    { create(:book, total_copies: 1) }

      before do
        create(:borrowing, user: member_a, book: book_a)
        create(:borrowing, :overdue, user: member_a, book: book_b)
        create(:borrowing, :due_today, user: member_b, book: book_c)
        get "/api/v1/dashboard", headers: auth_headers_for(librarian)
      end

      it "returns 200 OK" do
        expect(response).to have_http_status(:ok)
      end

      it "returns the total number of books" do
        expect(json_response[:total_books]).to eq(3)
      end

      it "returns the total number of copies across all books" do
        expect(json_response[:total_copies]).to eq(6)
      end

      it "returns the total number of currently borrowed books" do
        expect(json_response[:total_borrowed]).to eq(3)
      end

      it "returns books that are due today" do
        expect(json_response[:books_due_today].length).to eq(1)
        expect(json_response[:books_due_today].first[:member_email]).to eq(member_b.email)
        expect(json_response[:books_due_today].first[:book_title]).to eq(book_c.title)
      end

      it "returns members with overdue books" do
        expect(json_response[:members_with_overdue_books].length).to eq(1)
        expect(json_response[:members_with_overdue_books].first[:member_email]).to eq(member_a.email)
        expect(json_response[:members_with_overdue_books].first[:book_title]).to eq(book_b.title)
      end

      it "includes the number of days overdue for each overdue item" do
        days_overdue = json_response[:members_with_overdue_books].first[:days_overdue]
        expect(days_overdue).to be_a(Integer)
        expect(days_overdue).to be > 0
      end

      it "returns empty arrays when there are no due or overdue books" do
        Borrowing.destroy_all
        get "/api/v1/dashboard", headers: auth_headers_for(librarian)
        expect(json_response[:books_due_today]).to be_empty
        expect(json_response[:members_with_overdue_books]).to be_empty
      end
    end

    context "as a member" do
      let(:member) { create(:user, :member) }
      let(:book_a) { create(:book, total_copies: 2) }
      let(:book_b) { create(:book, total_copies: 2) }
      let(:book_c) { create(:book, total_copies: 2) }

      before do
        create(:borrowing, user: member, book: book_a)
        create(:borrowing, :overdue, user: member, book: book_b)
        create(:borrowing, :returned, user: member, book: book_c)
        get "/api/v1/dashboard", headers: auth_headers_for(member)
      end

      it "returns 200 OK" do
        expect(response).to have_http_status(:ok)
      end

      it "returns the member's active borrowings" do
        expect(json_response[:active_borrowings].length).to eq(2)
      end

      it "returns the member's overdue borrowings" do
        expect(json_response[:overdue_borrowings].length).to eq(1)
        expect(json_response[:overdue_borrowings].first[:book_title]).to eq(book_b.title)
        expect(json_response[:overdue_borrowings].first[:overdue]).to be true
      end

      it "returns the total number of borrowings including returned ones" do
        expect(json_response[:total_borrowed]).to eq(3)
      end

      it "returns the count of currently active borrowings" do
        expect(json_response[:total_active]).to eq(2)
      end

      it "returns the count of overdue borrowings" do
        expect(json_response[:total_overdue]).to eq(1)
      end

      it "includes book title, author, and dates in active borrowings" do
        item = json_response[:active_borrowings].first
        expect(item[:book_title]).to be_present
        expect(item[:book_author]).to be_present
        expect(item[:borrowed_at]).to be_present
        expect(item[:due_date]).to be_present
      end

      it "does not include other members' borrowings" do
        other_member = create(:user, :member)
        create(:borrowing, user: other_member)
        get "/api/v1/dashboard", headers: auth_headers_for(member)
        expect(json_response[:total_borrowed]).to eq(3)
      end
    end
  end
end
