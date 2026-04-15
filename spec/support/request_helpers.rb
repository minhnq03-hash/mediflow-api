# frozen_string_literal: true

module RequestHelpers
  def auth_headers(user)
    post '/api/v1/auth/sign_in', params: {
      user: {
        email: user.email,
        password: 'password123'
      }
    }, as: :json

    token = response.headers['Authorization']
    { 'Authorization' => token, 'Content-Type' => 'application/json' }
  end

  def json_body
    JSON.parse(response.body, symbolize_names: true)
  end
end