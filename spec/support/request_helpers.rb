# frozen_string_literal: true

module RequestHelpers
  def auth_headers_for(user)
    token = JsonWebToken.encode(user_id: user.id)
    { "Authorization" => "Bearer #{token}", "Content-Type" => "application/json" }
  end

  def json_response
    JSON.parse(response.body, symbolize_names: true)
  end
end
