# frozen_string_literal: true

require "rails_helper"

RSpec.describe Borrowing, type: :model do
  describe "validations" do
    it { is_expected.to validate_presence_of(:borrowed_at) }
    it { is_expected.to validate_presence_of(:due_date) }
  end

  describe "associations" do
    it { is_expected.to belong_to(:user) }
    it { is_expected.to belong_to(:book) }

    it "loads the associated book even when the book has been soft-deleted" do
      borrowing = create(:borrowing)
      book = borrowing.book
      book.borrowings.update_all(returned_at: Time.current)
      book.destroy
      expect(borrowing.reload.book).to eq(book)
    end
  end

  describe "scopes" do
    let!(:active_borrowing)    { create(:borrowing) }
    let!(:returned_borrowing)  { create(:borrowing, :returned) }
    let!(:overdue_borrowing)   { create(:borrowing, :overdue) }
    let!(:due_today_borrowing) { create(:borrowing, :due_today) }

    describe ".active" do
      it "includes borrowings without a returned_at" do
        expect(Borrowing.active).to include(active_borrowing, overdue_borrowing, due_today_borrowing)
      end

      it "excludes returned borrowings" do
        expect(Borrowing.active).not_to include(returned_borrowing)
      end
    end

    describe ".returned" do
      it "includes borrowings with a returned_at" do
        expect(Borrowing.returned).to include(returned_borrowing)
      end

      it "excludes active borrowings" do
        expect(Borrowing.returned).not_to include(active_borrowing)
      end
    end

    describe ".overdue" do
      it "includes active borrowings whose due_date is in the past" do
        expect(Borrowing.overdue).to include(overdue_borrowing)
      end

      it "excludes borrowings that are not yet due" do
        expect(Borrowing.overdue).not_to include(active_borrowing)
      end

      it "excludes returned borrowings even if they were overdue when returned" do
        expect(Borrowing.overdue).not_to include(returned_borrowing)
      end
    end

    describe ".due_today" do
      it "includes active borrowings due within today" do
        expect(Borrowing.due_today).to include(due_today_borrowing)
      end

      it "excludes borrowings due in the future" do
        expect(Borrowing.due_today).not_to include(active_borrowing)
      end

      it "excludes overdue borrowings" do
        expect(Borrowing.due_today).not_to include(overdue_borrowing)
      end
    end
  end

  describe "#active?" do
    it "is true when returned_at is nil" do
      expect(build(:borrowing, returned_at: nil)).to be_active
    end

    it "is false when returned_at is set" do
      expect(build(:borrowing, returned_at: Time.current)).not_to be_active
    end
  end

  describe "#returned?" do
    it "is true when returned_at is present" do
      expect(build(:borrowing, :returned)).to be_returned
    end

    it "is false when returned_at is nil" do
      expect(build(:borrowing)).not_to be_returned
    end
  end

  describe "#overdue?" do
    it "is true when active and the due_date is in the past" do
      expect(build(:borrowing, :overdue)).to be_overdue
    end

    it "is false when returned, even if the due_date was in the past" do
      expect(build(:borrowing, :returned)).not_to be_overdue
    end

    it "is false when active and the due_date is in the future" do
      expect(build(:borrowing)).not_to be_overdue
    end
  end

  describe "soft delete" do
    let!(:borrowing) { create(:borrowing) }

    it "excludes the borrowing from default queries after destroy" do
      borrowing.destroy
      expect(Borrowing.find_by(id: borrowing.id)).to be_nil
    end

    it "makes the borrowing findable via with_deleted" do
      borrowing.destroy
      expect(Borrowing.with_deleted.find_by(id: borrowing.id)).to be_present
    end

    it "sets deleted_at when destroyed" do
      expect { borrowing.destroy }.to change { borrowing.deleted_at }.from(nil)
    end

    it "can be restored after soft deletion" do
      borrowing.destroy
      borrowing.recover
      expect(Borrowing.find_by(id: borrowing.id)).to be_present
    end

    it "is excluded from the active scope after soft deletion" do
      borrowing.destroy
      expect(Borrowing.active).not_to include(borrowing)
    end
  end
end
