# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Api::V1::Borrowings", type: :request do
  let(:librarian)    { create(:user, :librarian) }
  let(:member)       { create(:user, :member) }
  let(:other_member) { create(:user, :member) }

  describe "GET /api/v1/borrowings" do
    let!(:member_borrowing)       { create(:borrowing, user: member) }
    let!(:other_member_borrowing) { create(:borrowing, user: other_member) }

    context "as a librarian" do
      it "returns all borrowings" do
        get "/api/v1/borrowings", headers: auth_headers_for(librarian)
        expect(response).to have_http_status(:ok)
        ids = json_response.map { |b| b[:id] }
        expect(ids).to include(member_borrowing.id, other_member_borrowing.id)
      end
    end

    context "as a member" do
      it "returns only their own borrowings" do
        get "/api/v1/borrowings", headers: auth_headers_for(member)
        expect(response).to have_http_status(:ok)
        expect(json_response.length).to eq(1)
        expect(json_response.first[:user_id]).to eq(member.id)
      end

      it "does not expose other members' borrowings" do
        get "/api/v1/borrowings", headers: auth_headers_for(member)
        ids = json_response.map { |b| b[:id] }
        expect(ids).not_to include(other_member_borrowing.id)
      end
    end

    it "returns 401 when unauthenticated" do
      get "/api/v1/borrowings"
      expect(response).to have_http_status(:unauthorized)
    end
  end

  describe "GET /api/v1/borrowings/:id" do
    let(:book)      { create(:book) }
    let!(:borrowing) { create(:borrowing, user: member, book: book) }

    context "as a librarian" do
      it "returns any borrowing" do
        get "/api/v1/borrowings/#{borrowing.id}", headers: auth_headers_for(librarian)
        expect(response).to have_http_status(:ok)
        expect(json_response[:id]).to eq(borrowing.id)
      end
    end

    context "as the borrowing owner" do
      it "returns their own borrowing with book and user details" do
        get "/api/v1/borrowings/#{borrowing.id}", headers: auth_headers_for(member)
        expect(response).to have_http_status(:ok)
        expect(json_response[:book][:title]).to eq(book.title)
        expect(json_response[:user][:email]).to eq(member.email)
      end
    end

    context "as a different member" do
      it "returns 403 Forbidden" do
        get "/api/v1/borrowings/#{borrowing.id}", headers: auth_headers_for(other_member)
        expect(response).to have_http_status(:forbidden)
      end
    end

    it "returns 404 for a non-existent borrowing" do
      get "/api/v1/borrowings/0", headers: auth_headers_for(librarian)
      expect(response).to have_http_status(:not_found)
    end

    it "returns 401 when unauthenticated" do
      get "/api/v1/borrowings/#{borrowing.id}"
      expect(response).to have_http_status(:unauthorized)
    end
  end

  describe "POST /api/v1/borrowings" do
    let(:book) { create(:book, total_copies: 2) }

    context "as a member" do
      it "creates a borrowing and returns 201 Created" do
        post "/api/v1/borrowings",
          params: { borrowing: { book_id: book.id } }.to_json,
          headers: auth_headers_for(member)

        expect(response).to have_http_status(:created)
        expect(json_response[:book_id]).to eq(book.id)
        expect(json_response[:user_id]).to eq(member.id)
      end

      it "sets the due_date to 14 days from today" do
        post "/api/v1/borrowings",
          params: { borrowing: { book_id: book.id } }.to_json,
          headers: auth_headers_for(member)

        due_date = Date.parse(json_response[:due_date])
        expect(due_date).to eq(14.days.from_now.to_date)
      end

      it "returns 422 when the member already has an active borrowing for the same book" do
        create(:borrowing, user: member, book: book)

        post "/api/v1/borrowings",
          params: { borrowing: { book_id: book.id } }.to_json,
          headers: auth_headers_for(member)

        expect(response).to have_http_status(:unprocessable_content)
        expect(json_response[:error]).to include("already have an active borrowing")
      end

      it "allows borrowing after returning a previously borrowed copy" do
        returned = create(:borrowing, :returned, user: member, book: book)

        post "/api/v1/borrowings",
          params: { borrowing: { book_id: book.id } }.to_json,
          headers: auth_headers_for(member)

        expect(response).to have_http_status(:created)
      end

      it "returns 422 when no copies are available" do
        create(:borrowing, book: book)
        create(:borrowing, book: book)

        post "/api/v1/borrowings",
          params: { borrowing: { book_id: book.id } }.to_json,
          headers: auth_headers_for(member)

        expect(response).to have_http_status(:unprocessable_content)
        expect(json_response[:error]).to include("No copies available")
      end

      it "returns 422 for a non-existent book" do
        post "/api/v1/borrowings",
          params: { borrowing: { book_id: 0 } }.to_json,
          headers: auth_headers_for(member)

        expect(response).to have_http_status(:unprocessable_content)
        expect(json_response[:error]).to eq("Book not found")
      end
    end

    context "as a librarian" do
      it "returns 403 Forbidden" do
        post "/api/v1/borrowings",
          params: { borrowing: { book_id: book.id } }.to_json,
          headers: auth_headers_for(librarian)

        expect(response).to have_http_status(:forbidden)
      end
    end

    it "returns 401 when unauthenticated" do
      post "/api/v1/borrowings",
        params: { borrowing: { book_id: book.id } }.to_json,
        headers: { "Content-Type" => "application/json" }

      expect(response).to have_http_status(:unauthorized)
    end
  end

  describe "PATCH /api/v1/borrowings/:id/return" do
    let(:book)      { create(:book) }
    let!(:borrowing) { create(:borrowing, user: member, book: book) }

    context "as a librarian" do
      it "marks the borrowing as returned and returns 200 OK" do
        patch "/api/v1/borrowings/#{borrowing.id}/return", headers: auth_headers_for(librarian)

        expect(response).to have_http_status(:ok)
        expect(json_response[:returned_at]).to be_present
        expect(json_response[:active]).to be false
      end

      it "persists returned_at in the database" do
        patch "/api/v1/borrowings/#{borrowing.id}/return", headers: auth_headers_for(librarian)
        expect(borrowing.reload.returned_at).to be_present
      end

      it "returns 422 when the borrowing has already been returned" do
        returned_borrowing = create(:borrowing, :returned)
        patch "/api/v1/borrowings/#{returned_borrowing.id}/return", headers: auth_headers_for(librarian)

        expect(response).to have_http_status(:unprocessable_content)
        expect(json_response[:error]).to include("already been returned")
      end

      it "returns 404 for a non-existent borrowing" do
        patch "/api/v1/borrowings/0/return", headers: auth_headers_for(librarian)
        expect(response).to have_http_status(:not_found)
      end
    end

    context "as a member" do
      it "returns 403 Forbidden" do
        patch "/api/v1/borrowings/#{borrowing.id}/return", headers: auth_headers_for(member)
        expect(response).to have_http_status(:forbidden)
      end

      it "does not mark the borrowing as returned" do
        patch "/api/v1/borrowings/#{borrowing.id}/return", headers: auth_headers_for(member)
        expect(borrowing.reload.returned_at).to be_nil
      end
    end

    it "returns 401 when unauthenticated" do
      patch "/api/v1/borrowings/#{borrowing.id}/return", headers: { "Content-Type" => "application/json" }
      expect(response).to have_http_status(:unauthorized)
    end
  end
end
