# frozen_string_literal: true

require "rails_helper"

RSpec.describe BookSearchQuery do
  let!(:clean_code)   { create(:book, title: "Clean Code",   author: "Robert Martin", genre: "Technology") }
  let!(:pragmatic)    { create(:book, title: "The Pragmatic Programmer", author: "Andrew Hunt",   genre: "Technology") }
  let!(:great_gatsby) { create(:book, title: "The Great Gatsby",         author: "F. Scott Fitzgerald", genre: "Classic Fiction") }

  def search(search_by:, query:)
    described_class.new(Book.all, { search_by: search_by, query: query }).call
  end

  describe "#call" do
    context "with no filters" do
      it "returns all books when query is blank" do
        result = described_class.new(Book.all, {}).call
        expect(result).to include(clean_code, pragmatic, great_gatsby)
      end

      it "returns all books when query is present but search_by is blank" do
        result = described_class.new(Book.all, { query: "code" }).call
        expect(result).to include(clean_code, pragmatic, great_gatsby)
      end

      it "returns all books when search_by is present but query is blank" do
        result = described_class.new(Book.all, { search_by: "title", query: "" }).call
        expect(result).to include(clean_code, pragmatic, great_gatsby)
      end
    end

    context "searching by title" do
      it "returns books with a matching title" do
        expect(search(search_by: "title", query: "clean")).to contain_exactly(clean_code)
      end

      it "is case-insensitive" do
        expect(search(search_by: "title", query: "CLEAN CODE")).to contain_exactly(clean_code)
      end

      it "supports partial matches" do
        expect(search(search_by: "title", query: "pragmatic")).to contain_exactly(pragmatic)
      end

      it "returns no results when nothing matches" do
        expect(search(search_by: "title", query: "xyz_no_match")).to be_empty
      end
    end

    context "searching by author" do
      it "returns books by the matching author" do
        expect(search(search_by: "author", query: "martin")).to contain_exactly(clean_code)
      end

      it "is case-insensitive" do
        expect(search(search_by: "author", query: "ROBERT MARTIN")).to contain_exactly(clean_code)
      end

      it "returns no results when nothing matches" do
        expect(search(search_by: "author", query: "unknown_author")).to be_empty
      end
    end

    context "searching by genre" do
      it "returns all books in the matching genre" do
        result = search(search_by: "genre", query: "technology")
        expect(result).to include(clean_code, pragmatic)
        expect(result).not_to include(great_gatsby)
      end

      it "is case-insensitive" do
        expect(search(search_by: "genre", query: "CLASSIC FICTION")).to contain_exactly(great_gatsby)
      end
    end

    context "with an unsupported search_by field" do
      it "returns all books without filtering" do
        result = search(search_by: "isbn", query: "anything")
        expect(result).to include(clean_code, pragmatic, great_gatsby)
      end

      it "returns all books when search_by is an arbitrary string" do
        result = search(search_by: "DROP TABLE books", query: "anything")
        expect(result).to include(clean_code, pragmatic, great_gatsby)
      end
    end

    context "with a custom scope" do
      it "respects the passed scope rather than using Book.all" do
        scope = Book.where(id: clean_code.id)
        result = described_class.new(scope, { search_by: "genre", query: "technology" }).call
        expect(result).to contain_exactly(clean_code)
        expect(result).not_to include(pragmatic)
      end
    end
  end
end
