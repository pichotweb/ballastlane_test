# frozen_string_literal: true

require "rails_helper"

RSpec.describe BorrowingPolicy, type: :policy do
  let(:librarian)    { create(:user, :librarian) }
  let(:member)       { create(:user, :member) }
  let(:other_member) { create(:user, :member) }
  let(:borrowing)    { create(:borrowing, user: member) }

  def policy(user)
    described_class.new(user, borrowing)
  end

  describe "#index?" do
    it "permits librarians" do
      expect(policy(librarian).index?).to be true
    end

    it "permits members" do
      expect(policy(member).index?).to be true
    end
  end

  describe "#show?" do
    it "permits librarians" do
      expect(policy(librarian).show?).to be true
    end

    it "permits the owner of the borrowing" do
      expect(policy(member).show?).to be true
    end

    it "denies a different member" do
      expect(policy(other_member).show?).to be false
    end
  end

  describe "#create?" do
    it "permits members" do
      expect(policy(member).create?).to be true
    end

    it "denies librarians" do
      expect(policy(librarian).create?).to be false
    end
  end

  describe "#return?" do
    it "permits librarians" do
      expect(policy(librarian).return?).to be true
    end

    it "denies the borrowing owner" do
      expect(policy(member).return?).to be false
    end

    it "denies other members" do
      expect(policy(other_member).return?).to be false
    end
  end

  describe "Scope" do
    let!(:member_borrowing)       { create(:borrowing, user: member) }
    let!(:other_member_borrowing) { create(:borrowing, user: other_member) }

    it "returns all borrowings for a librarian" do
      scope = described_class::Scope.new(librarian, Borrowing.all).resolve
      expect(scope).to include(member_borrowing, other_member_borrowing)
    end

    it "returns only the member's own borrowings" do
      scope = described_class::Scope.new(member, Borrowing.all).resolve
      expect(scope).to include(member_borrowing)
      expect(scope).not_to include(other_member_borrowing)
    end

    it "returns an empty relation when the member has no borrowings" do
      new_member = create(:user, :member)
      scope = described_class::Scope.new(new_member, Borrowing.all).resolve
      expect(scope).to be_empty
    end
  end
end
