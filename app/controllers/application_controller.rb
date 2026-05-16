# frozen_string_literal: true

class ApplicationController < ActionController::API
  include Pundit::Authorization

  before_action :authenticate_user!

  rescue_from Pundit::NotAuthorizedError,    with: :render_forbidden
  rescue_from JWT::DecodeError,             with: :render_unauthorized
  rescue_from JWT::ExpiredSignature,        with: :render_token_expired
  rescue_from ActiveRecord::RecordNotFound, with: :render_not_found

  private

  def authenticate_user!
    token = extract_token_from_header
    raise JWT::DecodeError, "Token is missing" unless token

    decoded = JsonWebToken.decode(token)
    @current_user = User.find(decoded[:user_id])
  rescue ActiveRecord::RecordNotFound
    render_unauthorized
  end

  def current_user
    @current_user
  end

  def extract_token_from_header
    header = request.headers["Authorization"]
    header&.split(" ")&.last
  end

  def render_forbidden
    render json: { error: "You are not authorized to perform this action" }, status: :forbidden
  end

  def render_unauthorized
    render json: { error: "Unauthorized" }, status: :unauthorized
  end

  def render_token_expired
    render json: { error: "Token has expired" }, status: :unauthorized
  end

  def render_not_found
    render json: { error: "Resource not found" }, status: :not_found
  end
end
