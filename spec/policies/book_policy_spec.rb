# frozen_string_literal: true

require "rails_helper"

RSpec.describe BookPolicy, type: :policy do
  let(:librarian) { build(:user, :librarian) }
  let(:member)    { build(:user, :member) }
  let(:book)      { build(:book) }

  def policy(user)
    described_class.new(user, book)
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

    it "permits members" do
      expect(policy(member).show?).to be true
    end
  end

  describe "#create?" do
    it "permits librarians" do
      expect(policy(librarian).create?).to be true
    end

    it "denies members" do
      expect(policy(member).create?).to be false
    end
  end

  describe "#update?" do
    it "permits librarians" do
      expect(policy(librarian).update?).to be true
    end

    it "denies members" do
      expect(policy(member).update?).to be false
    end
  end

  describe "#destroy?" do
    it "permits librarians" do
      expect(policy(librarian).destroy?).to be true
    end

    it "denies members" do
      expect(policy(member).destroy?).to be false
    end
  end

  describe "Scope" do
    let!(:book_a) { create(:book) }
    let!(:book_b) { create(:book) }

    it "returns all books for a librarian" do
      scope = described_class::Scope.new(create(:user, :librarian), Book.all).resolve
      expect(scope).to include(book_a, book_b)
    end

    it "returns all books for a member" do
      scope = described_class::Scope.new(create(:user, :member), Book.all).resolve
      expect(scope).to include(book_a, book_b)
    end
  end
end
