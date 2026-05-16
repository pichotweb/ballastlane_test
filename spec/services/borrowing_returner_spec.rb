# frozen_string_literal: true

require "rails_helper"

RSpec.describe BorrowingReturner do
  describe "#call" do
    context "when the borrowing is active" do
      let(:borrowing) { create(:borrowing) }

      subject(:result) { described_class.new(borrowing).call }

      it "returns a successful result" do
        expect(result).to be_success
      end

      it "sets returned_at on the borrowing" do
        expect(result.borrowing.returned_at).to be_present
      end

      it "sets returned_at to approximately the current time" do
        freeze_time do
          expect(result.borrowing.returned_at.to_i).to eq(Time.current.to_i)
        end
      end

      it "persists returned_at in the database" do
        result
        expect(borrowing.reload.returned_at).to be_present
      end

      it "makes the borrowing inactive" do
        expect(result.borrowing).not_to be_active
      end
    end

    context "when the borrowing has already been returned" do
      let(:borrowing) { create(:borrowing, :returned) }

      subject(:result) { described_class.new(borrowing).call }

      it "returns a failure" do
        expect(result).to be_failure
      end

      it "returns an explanatory error message" do
        expect(result.error).to eq("This borrowing has already been returned")
      end

      it "does not update returned_at again" do
        original_returned_at = borrowing.returned_at
        result
        expect(borrowing.reload.returned_at.to_i).to eq(original_returned_at.to_i)
      end
    end
  end
end
