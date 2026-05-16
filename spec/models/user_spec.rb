# frozen_string_literal: true

require "rails_helper"

RSpec.describe User, type: :model do
  describe "validations" do
    subject { build(:user) }

    it { is_expected.to validate_presence_of(:email) }
    it { is_expected.to validate_uniqueness_of(:email).case_insensitive }
    it { is_expected.to have_secure_password }

    it "rejects an invalid email format" do
      user = build(:user, email: "not-an-email")
      expect(user).not_to be_valid
    end

    it "accepts a valid email format" do
      user = build(:user, email: "valid@example.com")
      expect(user).to be_valid
    end
  end

  describe "associations" do
    it { is_expected.to have_many(:borrowings).dependent(:restrict_with_error) }
  end

  describe "roles" do
    it "defaults to member" do
      user = build(:user)
      expect(user).to be_role_member
    end

    it "recognises librarian role" do
      user = build(:user, :librarian)
      expect(user.librarian?).to be true
      expect(user.member?).to be false
    end

    it "recognises member role" do
      user = build(:user, :member)
      expect(user.member?).to be true
      expect(user.librarian?).to be false
    end
  end

  describe "email normalisation" do
    it "downcases email before saving" do
      user = create(:user, email: "USER@EXAMPLE.COM")
      expect(user.reload.email).to eq("user@example.com")
    end

    it "is found by its downcased email after saving with mixed case" do
      create(:user, email: "Mixed@Example.com")
      expect(User.find_by(email: "mixed@example.com")).to be_present
    end
  end

  describe "password authentication" do
    let(:user) { create(:user, password: "secret123", password_confirmation: "secret123") }

    it "returns the user on correct password" do
      expect(user.authenticate("secret123")).to eq(user)
    end

    it "returns false on wrong password" do
      expect(user.authenticate("wrongpassword")).to be false
    end
  end

  describe "soft delete" do
    let!(:user) { create(:user) }

    it "excludes the user from default queries after destroy" do
      user.destroy
      expect(User.find_by(id: user.id)).to be_nil
    end

    it "makes the user findable via with_deleted after destroy" do
      user.destroy
      expect(User.with_deleted.find_by(id: user.id)).to be_present
    end

    it "sets deleted_at when destroyed" do
      expect { user.destroy }.to change { user.deleted_at }.from(nil)
    end

    it "can be restored after soft deletion" do
      user.destroy
      user.recover
      expect(User.find_by(id: user.id)).to be_present
    end

    it "does not soft-delete the user when they have active borrowings" do
      create(:borrowing, user: user)
      user.destroy
      expect(User.find_by(id: user.id)).to be_present
    end
  end
end
