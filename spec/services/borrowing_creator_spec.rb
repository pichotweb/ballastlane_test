# frozen_string_literal: true

require "rails_helper"

RSpec.describe BorrowingCreator do
  let(:member) { create(:user, :member) }
  let(:book)   { create(:book, total_copies: 2) }

  subject(:result) { described_class.new(member, book.id).call }

  describe "#call" do
    context "when all conditions are met" do
      it "returns a successful result" do
        expect(result).to be_success
      end

      it "creates a persisted borrowing record" do
        expect(result.borrowing).to be_persisted
      end

      it "assigns the correct user and book" do
        expect(result.borrowing.user).to eq(member)
        expect(result.borrowing.book).to eq(book)
      end

      it "sets borrowed_at to the current time" do
        freeze_time do
          expect(result.borrowing.borrowed_at.to_i).to eq(Time.current.to_i)
        end
      end

      it "sets due_date exactly 14 days after borrowed_at" do
        borrowing = result.borrowing
        expect(borrowing.due_date.to_date).to eq((borrowing.borrowed_at + 14.days).to_date)
      end

      it "creates a record in the database" do
        expect { result }.to change(Borrowing, :count).by(1)
      end
    end

    context "when the book does not exist" do
      subject(:result) { described_class.new(member, 0).call }

      it "returns a failure" do
        expect(result).to be_failure
      end

      it "returns an explanatory error message" do
        expect(result.error).to eq("Book not found")
      end

      it "does not create a borrowing" do
        expect { result }.not_to change(Borrowing, :count)
      end
    end

    context "when the member already has an active borrowing for the same book" do
      before { create(:borrowing, user: member, book: book) }

      it "returns a failure" do
        expect(result).to be_failure
      end

      it "returns an explanatory error message" do
        expect(result.error).to include("already have an active borrowing")
      end

      it "does not create a second borrowing" do
        expect { result }.not_to change(Borrowing, :count)
      end
    end

    context "when the member has a returned borrowing for the same book" do
      before { create(:borrowing, :returned, user: member, book: book) }

      it "allows borrowing again" do
        expect(result).to be_success
      end

      it "creates a new borrowing record" do
        expect { result }.to change(Borrowing, :count).by(1)
      end
    end

    context "when no copies are available" do
      before do
        create(:borrowing, book: book)
        create(:borrowing, book: book)
      end

      it "returns a failure" do
        expect(result).to be_failure
      end

      it "returns an explanatory error message" do
        expect(result.error).to eq("No copies available for this book")
      end

      it "does not create a borrowing" do
        expect { result }.not_to change(Borrowing, :count)
      end
    end

    context "when the last available copy is taken by the same member returning then reborrowing" do
      let(:single_copy_book) { create(:book, total_copies: 1) }

      it "allows the member to borrow after returning" do
        create(:borrowing, :returned, user: member, book: single_copy_book)
        result = described_class.new(member, single_copy_book.id).call
        expect(result).to be_success
      end
    end
  end
end
