# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Api::V1::Books", type: :request do
  let(:librarian) { create(:user, :librarian) }
  let(:member)    { create(:user, :member) }

  describe "GET /api/v1/books" do
    let!(:clean_code) { create(:book, title: "Clean Code", author: "Robert Martin", genre: "Technology") }
    let!(:pragmatic)  { create(:book, title: "The Pragmatic Programmer", author: "Andrew Hunt", genre: "Technology") }
    let!(:gatsby)     { create(:book, title: "The Great Gatsby", author: "Fitzgerald", genre: "Classic") }

    it "returns all books for an authenticated member" do
      get "/api/v1/books", headers: auth_headers_for(member)
      expect(response).to have_http_status(:ok)
      expect(json_response.length).to eq(3)
    end

    it "returns all books for an authenticated librarian" do
      get "/api/v1/books", headers: auth_headers_for(librarian)
      expect(response).to have_http_status(:ok)
      expect(json_response.length).to eq(3)
    end

    it "returns 401 when unauthenticated" do
      get "/api/v1/books"
      expect(response).to have_http_status(:unauthorized)
    end

    it "includes available_copies in the response" do
      create(:borrowing, book: clean_code)
      get "/api/v1/books", headers: auth_headers_for(member)
      result = json_response.find { |b| b[:id] == clean_code.id }
      expect(result[:available_copies]).to eq(clean_code.total_copies - 1)
    end

    context "search by title" do
      it "returns only books matching the title" do
        get "/api/v1/books", params: { search_by: "title", query: "clean" }, headers: auth_headers_for(member)
        expect(json_response.length).to eq(1)
        expect(json_response.first[:title]).to eq("Clean Code")
      end

      it "is case-insensitive" do
        get "/api/v1/books", params: { search_by: "title", query: "CLEAN CODE" }, headers: auth_headers_for(member)
        expect(json_response.length).to eq(1)
      end
    end

    context "search by author" do
      it "returns only books by the matching author" do
        get "/api/v1/books", params: { search_by: "author", query: "martin" }, headers: auth_headers_for(member)
        expect(json_response.length).to eq(1)
        expect(json_response.first[:author]).to eq("Robert Martin")
      end
    end

    context "search by genre" do
      it "returns all books in the matching genre" do
        get "/api/v1/books", params: { search_by: "genre", query: "technology" }, headers: auth_headers_for(member)
        ids = json_response.map { |b| b[:id] }
        expect(ids).to include(clean_code.id, pragmatic.id)
        expect(ids).not_to include(gatsby.id)
      end
    end

    context "with an unsupported search_by field" do
      it "returns all books without filtering" do
        get "/api/v1/books", params: { search_by: "isbn", query: "anything" }, headers: auth_headers_for(member)
        expect(json_response.length).to eq(3)
      end
    end

    it "does not return soft-deleted books" do
      clean_code.destroy
      get "/api/v1/books", headers: auth_headers_for(member)
      expect(json_response.length).to eq(2)
    end
  end

  describe "GET /api/v1/books/:id" do
    let!(:book) { create(:book, total_copies: 3) }

    it "returns the book with availability data" do
      create(:borrowing, book: book)
      get "/api/v1/books/#{book.id}", headers: auth_headers_for(member)

      expect(response).to have_http_status(:ok)
      expect(json_response[:id]).to eq(book.id)
      expect(json_response[:available_copies]).to eq(2)
      expect(json_response[:available]).to be true
    end

    it "returns 404 for a non-existent book" do
      get "/api/v1/books/0", headers: auth_headers_for(member)
      expect(response).to have_http_status(:not_found)
    end

    it "returns 401 when unauthenticated" do
      get "/api/v1/books/#{book.id}"
      expect(response).to have_http_status(:unauthorized)
    end
  end

  describe "POST /api/v1/books" do
    let(:valid_params) do
      { book: { title: "New Book", author: "Some Author", genre: "Fiction", isbn: "978-1-23-456789-0", total_copies: 2 } }
    end

    context "as a librarian" do
      it "creates the book and returns 201 Created" do
        post "/api/v1/books", params: valid_params.to_json, headers: auth_headers_for(librarian)
        expect(response).to have_http_status(:created)
        expect(json_response[:title]).to eq("New Book")
      end

      it "persists the book in the database" do
        expect {
          post "/api/v1/books", params: valid_params.to_json, headers: auth_headers_for(librarian)
        }.to change(Book, :count).by(1)
      end

      it "returns 422 when required fields are missing" do
        post "/api/v1/books", params: { book: { title: "" } }.to_json, headers: auth_headers_for(librarian)
        expect(response).to have_http_status(:unprocessable_content)
        expect(json_response[:errors]).to be_present
      end

      it "returns 422 when the ISBN is already taken" do
        create(:book, isbn: "978-1-23-456789-0")
        post "/api/v1/books", params: valid_params.to_json, headers: auth_headers_for(librarian)
        expect(response).to have_http_status(:unprocessable_content)
      end
    end

    context "as a member" do
      it "returns 403 Forbidden" do
        post "/api/v1/books", params: valid_params.to_json, headers: auth_headers_for(member)
        expect(response).to have_http_status(:forbidden)
      end

      it "does not create any book" do
        expect {
          post "/api/v1/books", params: valid_params.to_json, headers: auth_headers_for(member)
        }.not_to change(Book, :count)
      end
    end

    it "returns 401 when unauthenticated" do
      post "/api/v1/books", params: valid_params.to_json, headers: { "Content-Type" => "application/json" }
      expect(response).to have_http_status(:unauthorized)
    end
  end

  describe "PATCH /api/v1/books/:id" do
    let!(:book) { create(:book, title: "Original Title") }

    context "as a librarian" do
      it "updates the book and returns 200 OK" do
        patch "/api/v1/books/#{book.id}",
          params: { book: { title: "Updated Title", total_copies: 5 } }.to_json,
          headers: auth_headers_for(librarian)

        expect(response).to have_http_status(:ok)
        expect(json_response[:title]).to eq("Updated Title")
        expect(json_response[:total_copies]).to eq(5)
      end

      it "persists the change in the database" do
        patch "/api/v1/books/#{book.id}",
          params: { book: { title: "Updated Title" } }.to_json,
          headers: auth_headers_for(librarian)

        expect(book.reload.title).to eq("Updated Title")
      end

      it "returns 422 when the update makes the book invalid" do
        patch "/api/v1/books/#{book.id}",
          params: { book: { title: "" } }.to_json,
          headers: auth_headers_for(librarian)

        expect(response).to have_http_status(:unprocessable_content)
      end

      it "returns 404 for a non-existent book" do
        patch "/api/v1/books/0", params: { book: { title: "x" } }.to_json, headers: auth_headers_for(librarian)
        expect(response).to have_http_status(:not_found)
      end
    end

    context "as a member" do
      it "returns 403 Forbidden" do
        patch "/api/v1/books/#{book.id}",
          params: { book: { title: "Hacked" } }.to_json,
          headers: auth_headers_for(member)

        expect(response).to have_http_status(:forbidden)
      end

      it "does not change the book" do
        patch "/api/v1/books/#{book.id}",
          params: { book: { title: "Hacked" } }.to_json,
          headers: auth_headers_for(member)

        expect(book.reload.title).to eq("Original Title")
      end
    end

    it "returns 401 when unauthenticated" do
      patch "/api/v1/books/#{book.id}", params: { book: { title: "x" } }.to_json,
        headers: { "Content-Type" => "application/json" }
      expect(response).to have_http_status(:unauthorized)
    end
  end

  describe "DELETE /api/v1/books/:id" do
    let!(:book) { create(:book) }

    context "as a librarian" do
      it "soft-deletes the book and returns 200 OK" do
        delete "/api/v1/books/#{book.id}", headers: auth_headers_for(librarian)
        expect(response).to have_http_status(:ok)
      end

      it "removes the book from the default scope" do
        delete "/api/v1/books/#{book.id}", headers: auth_headers_for(librarian)
        expect(Book.find_by(id: book.id)).to be_nil
      end

      it "retains the book record with a deleted_at timestamp" do
        delete "/api/v1/books/#{book.id}", headers: auth_headers_for(librarian)
        expect(Book.with_deleted.find(book.id).deleted_at).to be_present
      end

      it "returns 422 when the book has active borrowings" do
        create(:borrowing, book: book)
        delete "/api/v1/books/#{book.id}", headers: auth_headers_for(librarian)
        expect(response).to have_http_status(:unprocessable_content)
        expect(Book.find_by(id: book.id)).to be_present
      end

      it "returns 404 for a non-existent book" do
        delete "/api/v1/books/0", headers: auth_headers_for(librarian)
        expect(response).to have_http_status(:not_found)
      end
    end

    context "as a member" do
      it "returns 403 Forbidden" do
        delete "/api/v1/books/#{book.id}", headers: auth_headers_for(member)
        expect(response).to have_http_status(:forbidden)
      end

      it "does not delete the book" do
        delete "/api/v1/books/#{book.id}", headers: auth_headers_for(member)
        expect(Book.find_by(id: book.id)).to be_present
      end
    end

    it "returns 401 when unauthenticated" do
      delete "/api/v1/books/#{book.id}", headers: { "Content-Type" => "application/json" }
      expect(response).to have_http_status(:unauthorized)
    end
  end
end
