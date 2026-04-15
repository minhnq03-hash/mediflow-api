# frozen_string_literal: true

module Auth
  class RefreshTokenService < ApplicationService
    def initialize(token:)
      @token = token
    end

    def call
      decoded = decode_token
      return failure(errors: ['Invalid token']) unless decoded

      user = User.find_by(id: decoded['sub'])
      return failure(errors: ['User not found']) unless user
      return failure(errors: ['Account is inactive']) unless user.status_active?

      new_token = generate_token(user)
      success(data: { token: new_token, user: user })
    rescue JWT::ExpiredSignature
      failure(errors: ['Token has expired'])
    rescue JWT::DecodeError => e
      failure(errors: ["Invalid token: #{e.message}"])
    end

    private

    def decode_token
      JWT.decode(
        @token,
        ENV.fetch('DEVISE_JWT_SECRET_KEY'),
        true,
        algorithm: 'HS256'
      ).first
    rescue JWT::DecodeError
      nil
    end

    def generate_token(user)
      payload = {
        'sub'   => user.id,
        'email' => user.email,
        'role'  => user.primary_role,
        'iat'   => Time.current.to_i,
        'exp'   => 24.hours.from_now.to_i
      }

      JWT.encode(
        payload,
        ENV.fetch('DEVISE_JWT_SECRET_KEY'),
        'HS256'
      )
    end
  end
end