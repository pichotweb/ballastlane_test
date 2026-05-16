# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Api::V1::Auth", type: :request do
  let(:json_headers) { { "Content-Type" => "application/json" } }

  describe "POST /api/v1/auth/register" do
    let(:valid_params) do
      { user: { email: "new@example.com", password: "password123", password_confirmation: "password123" } }
    end

    context "with valid params" do
      before { post "/api/v1/auth/register", params: valid_params.to_json, headers: json_headers }

      it "returns 201 Created" do
        expect(response).to have_http_status(:created)
      end

      it "returns a JWT token" do
        expect(json_response[:token]).to be_present
      end

      it "returns the user email" do
        expect(json_response[:user][:email]).to eq("new@example.com")
      end

      it "always registers as member regardless of any role param sent" do
        params = valid_params.deep_merge(user: { email: "another@example.com", role: "librarian" })
        post "/api/v1/auth/register", params: params.to_json, headers: json_headers
        expect(json_response[:user][:role]).to eq("member")
      end

      it "creates a user record in the database" do
        expect(User.find_by(email: "new@example.com")).to be_present
      end
    end

    context "with an email that is already taken" do
      before { create(:user, email: "new@example.com") }

      it "returns 422 Unprocessable Entity" do
        post "/api/v1/auth/register", params: valid_params.to_json, headers: json_headers
        expect(response).to have_http_status(:unprocessable_content)
      end

      it "returns a validation error message" do
        post "/api/v1/auth/register", params: valid_params.to_json, headers: json_headers
        expect(json_response[:errors]).to be_present
      end
    end

    context "with a missing email" do
      it "returns 422 Unprocessable Entity" do
        params = valid_params.deep_merge(user: { email: "" })
        post "/api/v1/auth/register", params: params.to_json, headers: json_headers
        expect(response).to have_http_status(:unprocessable_content)
      end
    end

    context "with mismatched password confirmation" do
      it "returns 422 Unprocessable Entity" do
        params = valid_params.deep_merge(user: { password_confirmation: "different" })
        post "/api/v1/auth/register", params: params.to_json, headers: json_headers
        expect(response).to have_http_status(:unprocessable_content)
      end
    end
  end

  describe "POST /api/v1/auth/login" do
    let!(:user) { create(:user, email: "member@example.com", password: "password123", password_confirmation: "password123") }

    context "with correct credentials" do
      before do
        post "/api/v1/auth/login",
          params: { user: { email: "member@example.com", password: "password123" } }.to_json,
          headers: json_headers
      end

      it "returns 200 OK" do
        expect(response).to have_http_status(:ok)
      end

      it "returns a JWT token" do
        expect(json_response[:token]).to be_present
      end

      it "returns the user's email and role" do
        expect(json_response[:user][:email]).to eq("member@example.com")
        expect(json_response[:user][:role]).to eq("member")
      end
    end

    context "with email in different case" do
      it "authenticates successfully" do
        post "/api/v1/auth/login",
          params: { user: { email: "MEMBER@EXAMPLE.COM", password: "password123" } }.to_json,
          headers: json_headers
        expect(response).to have_http_status(:ok)
      end
    end

    context "with wrong password" do
      it "returns 401 Unauthorized" do
        post "/api/v1/auth/login",
          params: { user: { email: user.email, password: "wrongpassword" } }.to_json,
          headers: json_headers
        expect(response).to have_http_status(:unauthorized)
      end
    end

    context "with an unknown email" do
      it "returns 401 Unauthorized" do
        post "/api/v1/auth/login",
          params: { user: { email: "nobody@example.com", password: "password123" } }.to_json,
          headers: json_headers
        expect(response).to have_http_status(:unauthorized)
      end
    end
  end

  describe "DELETE /api/v1/auth/logout" do
    let(:user) { create(:user) }

    it "returns 200 OK when authenticated" do
      delete "/api/v1/auth/logout", headers: auth_headers_for(user)
      expect(response).to have_http_status(:ok)
    end

    it "returns 401 Unauthorized when no token is provided" do
      delete "/api/v1/auth/logout"
      expect(response).to have_http_status(:unauthorized)
    end
  end

  describe "token validation middleware" do
    let(:user) { create(:user) }

    it "returns 401 when Authorization header is missing" do
      get "/api/v1/books"
      expect(response).to have_http_status(:unauthorized)
    end

    it "returns 401 when the token is malformed" do
      get "/api/v1/books", headers: { "Authorization" => "Bearer not.a.valid.token" }
      expect(response).to have_http_status(:unauthorized)
    end

    it "returns 401 with expired-token message when the token is expired" do
      expired_token = JWT.encode(
        { user_id: user.id, exp: 1.hour.ago.to_i },
        Rails.application.secret_key_base
      )
      get "/api/v1/books", headers: { "Authorization" => "Bearer #{expired_token}" }
      expect(response).to have_http_status(:unauthorized)
      expect(json_response[:error]).to eq("Token has expired")
    end

    it "returns 401 when the token belongs to a deleted user" do
      headers = auth_headers_for(user)
      user.destroy
      get "/api/v1/books", headers: headers
      expect(response).to have_http_status(:unauthorized)
    end
  end
end
