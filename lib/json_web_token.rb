# frozen_string_literal: true

class JsonWebToken
  SECRET_KEY = Rails.application.secret_key_base
  TOKEN_EXPIRY = 24.hours

  def self.encode(payload)
    expiry = Time.current.to_i + TOKEN_EXPIRY.to_i
    JWT.encode(payload.merge(exp: expiry), SECRET_KEY)
  end

  def self.decode(token)
    decoded = JWT.decode(token, SECRET_KEY).first
    HashWithIndifferentAccess.new(decoded)
  rescue JWT::ExpiredSignature
    raise JWT::ExpiredSignature, "Token has expired"
  rescue JWT::DecodeError => exception
    raise JWT::DecodeError, exception.message
  end
end
