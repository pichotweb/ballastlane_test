# frozen_string_literal: true

require "rails_helper"

RSpec.describe JsonWebToken do
  let(:payload) { { user_id: 42 } }

  describe ".encode" do
    it "returns a non-empty string token" do
      token = described_class.encode(payload)
      expect(token).to be_a(String)
      expect(token).to be_present
    end

    it "encodes the payload so that decode recovers it" do
      token = described_class.encode(payload)
      decoded = described_class.decode(token)
      expect(decoded[:user_id]).to eq(42)
    end

    it "includes an expiry in the token" do
      token = described_class.encode(payload)
      decoded = described_class.decode(token)
      expect(decoded[:exp]).to be_present
    end
  end

  describe ".decode" do
    it "returns a HashWithIndifferentAccess" do
      token = described_class.encode(payload)
      decoded = described_class.decode(token)
      expect(decoded).to be_a(HashWithIndifferentAccess)
    end

    it "allows access by both string and symbol keys" do
      token = described_class.encode(payload)
      decoded = described_class.decode(token)
      expect(decoded["user_id"]).to eq(42)
      expect(decoded[:user_id]).to eq(42)
    end

    it "raises JWT::ExpiredSignature for an expired token" do
      expired_token = JWT.encode(
        payload.merge(exp: 1.hour.ago.to_i),
        Rails.application.secret_key_base
      )
      expect { described_class.decode(expired_token) }.to raise_error(JWT::ExpiredSignature)
    end

    it "raises JWT::DecodeError for a malformed token" do
      expect { described_class.decode("not.a.valid.jwt") }.to raise_error(JWT::DecodeError)
    end

    it "raises JWT::DecodeError for a token signed with a different key" do
      foreign_token = JWT.encode(payload, "wrong_secret_key")
      expect { described_class.decode(foreign_token) }.to raise_error(JWT::DecodeError)
    end
  end
end
