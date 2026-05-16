# frozen_string_literal: true

require "rails_helper"

RSpec.describe MemberDashboardQuery do
  let(:member)       { create(:user, :member) }
  let(:other_member) { create(:user, :member) }

  subject(:result) { described_class.new(member).call }

  describe "#call" do
    context "with no borrowings" do
      it "returns empty lists and zero counts" do
        expect(result[:active_borrowings]).to be_empty
        expect(result[:overdue_borrowings]).to be_empty
        expect(result[:total_borrowed]).to eq(0)
        expect(result[:total_active]).to eq(0)
        expect(result[:total_overdue]).to eq(0)
      end
    end

    context "with a mix of active, overdue, and returned borrowings" do
      let(:book_a) { create(:book) }
      let(:book_b) { create(:book) }
      let(:book_c) { create(:book) }

      before do
        create(:borrowing, user: member, book: book_a)
        create(:borrowing, :overdue, user: member, book: book_b)
        create(:borrowing, :returned, user: member, book: book_c)
      end

      it "returns active borrowings (including overdue ones)" do
        expect(result[:active_borrowings].length).to eq(2)
      end

      it "returns only overdue borrowings in the overdue list" do
        expect(result[:overdue_borrowings].length).to eq(1)
        expect(result[:overdue_borrowings].first[:book_title]).to eq(book_b.title)
      end

      it "marks overdue borrowings with overdue: true" do
        expect(result[:overdue_borrowings].first[:overdue]).to be true
      end

      it "counts total_borrowed including returned borrowings" do
        expect(result[:total_borrowed]).to eq(3)
      end

      it "counts total_active as active-only (not returned)" do
        expect(result[:total_active]).to eq(2)
      end

      it "counts total_overdue correctly" do
        expect(result[:total_overdue]).to eq(1)
      end

      it "includes book_title, book_author, borrowed_at, and due_date in each item" do
        item = result[:active_borrowings].first
        expect(item[:book_title]).to be_present
        expect(item[:book_author]).to be_present
        expect(item[:borrowed_at]).to be_present
        expect(item[:due_date]).to be_present
      end
    end

    context "with borrowings from other members" do
      before do
        create(:borrowing, user: member, book: create(:book))
        create(:borrowing, user: other_member, book: create(:book))
      end

      it "only includes the requesting member's borrowings" do
        expect(result[:total_borrowed]).to eq(1)
        expect(result[:active_borrowings].length).to eq(1)
      end
    end
  end
end
