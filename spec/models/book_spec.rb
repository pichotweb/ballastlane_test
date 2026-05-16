# frozen_string_literal: true

require "rails_helper"

RSpec.describe Book, type: :model do
  describe "validations" do
    subject { build(:book) }

    it { is_expected.to validate_presence_of(:title) }
    it { is_expected.to validate_presence_of(:author) }
    it { is_expected.to validate_presence_of(:genre) }
    it { is_expected.to validate_presence_of(:isbn) }
    it { is_expected.to validate_uniqueness_of(:isbn).ignoring_case_sensitivity }
    it { is_expected.to validate_numericality_of(:total_copies).is_greater_than(0) }

    it "rejects total_copies of zero" do
      book = build(:book, total_copies: 0)
      expect(book).not_to be_valid
    end

    it "rejects a duplicate ISBN" do
      create(:book, isbn: "978-3-16-148410-0")
      duplicate = build(:book, isbn: "978-3-16-148410-0")
      expect(duplicate).not_to be_valid
    end
  end

  describe "associations" do
    it { is_expected.to have_many(:borrowings).dependent(:restrict_with_error) }
  end

  describe "#available_copies" do
    it "equals total_copies when there are no borrowings" do
      book = create(:book, total_copies: 3)
      expect(book.available_copies).to eq(3)
    end

    it "decreases by the number of active borrowings" do
      book = create(:book, total_copies: 3)
      create(:borrowing, book: book)
      create(:borrowing, book: book)
      expect(book.available_copies).to eq(1)
    end

    it "does not count returned borrowings against availability" do
      book = create(:book, total_copies: 3)
      create(:borrowing, :returned, book: book)
      expect(book.available_copies).to eq(3)
    end

    it "does not count soft-deleted borrowings against availability" do
      book = create(:book, total_copies: 3)
      borrowing = create(:borrowing, book: book)
      borrowing.destroy
      expect(book.available_copies).to eq(3)
    end

    it "reaches zero when all copies are borrowed" do
      book = create(:book, total_copies: 1)
      create(:borrowing, book: book)
      expect(book.available_copies).to eq(0)
    end
  end

  describe "#available?" do
    it "is true when copies are available" do
      book = create(:book, total_copies: 2)
      expect(book).to be_available
    end

    it "is false when all copies are borrowed" do
      book = create(:book, total_copies: 1)
      create(:borrowing, book: book)
      expect(book).not_to be_available
    end
  end

  describe "soft delete" do
    let!(:book) { create(:book) }

    it "excludes the book from default queries after destroy" do
      book.destroy
      expect(Book.find_by(id: book.id)).to be_nil
    end

    it "makes the book findable via with_deleted after destroy" do
      book.destroy
      expect(Book.with_deleted.find_by(id: book.id)).to be_present
    end

    it "sets deleted_at when destroyed" do
      expect { book.destroy }.to change { book.deleted_at }.from(nil)
    end

    it "can be restored after soft deletion" do
      book.destroy
      book.recover
      expect(Book.find_by(id: book.id)).to be_present
    end

    it "does not soft-delete the book when it has active borrowings" do
      create(:borrowing, book: book)
      book.destroy
      expect(Book.find_by(id: book.id)).to be_present
    end

    it "does not appear in search scopes after being soft-deleted" do
      book.destroy
      expect(Book.search_by_title(book.title)).to be_empty
    end
  end

  describe "search scopes" do
    let!(:clean_code)   { create(:book, title: "Clean Code",   author: "Robert Martin", genre: "Technology") }
    let!(:pragmatic)    { create(:book, title: "The Pragmatic Programmer", author: "Andrew Hunt", genre: "Technology") }
    let!(:great_gatsby) { create(:book, title: "The Great Gatsby", author: "Fitzgerald",  genre: "Classic Fiction") }

    describe ".search_by_title" do
      it "returns books matching a partial, case-insensitive title" do
        expect(Book.search_by_title("clean")).to include(clean_code)
        expect(Book.search_by_title("clean")).not_to include(pragmatic)
      end

      it "is case-insensitive" do
        expect(Book.search_by_title("CLEAN CODE")).to include(clean_code)
      end
    end

    describe ".search_by_author" do
      it "returns books matching a partial, case-insensitive author" do
        expect(Book.search_by_author("martin")).to include(clean_code)
        expect(Book.search_by_author("martin")).not_to include(pragmatic)
      end
    end

    describe ".search_by_genre" do
      it "returns all books in the matching genre" do
        expect(Book.search_by_genre("technology")).to include(clean_code, pragmatic)
        expect(Book.search_by_genre("technology")).not_to include(great_gatsby)
      end
    end
  end
end
