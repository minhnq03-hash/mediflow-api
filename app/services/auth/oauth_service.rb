# frozen_string_literal: true

module Auth
  class OauthService < ApplicationService
    def initialize(auth_data:)
      @auth_data = auth_data
    end

    def call
      user = find_or_create_user
      return failure(errors: ['OAuth authentication failed']) unless user

      success(data: user)
    end

    private

    def find_or_create_user
      # Tìm user theo OAuth provider + uid
      user = User.find_by(
        provider: @auth_data['provider'],
        uid:      @auth_data['uid']
      )

      # Tìm theo email nếu không tìm thấy
      user ||= User.find_by(email: @auth_data.dig('info', 'email'))

      if user
        # Update OAuth info
        user.update!(
          provider:         @auth_data['provider'],
          uid:              @auth_data['uid'],
          oauth_token:      @auth_data.dig('credentials', 'token'),
          oauth_expires_at: Time.at(@auth_data.dig('credentials', 'expires_at').to_i)
        )
      else
        # Tạo user mới
        user = User.create!(
          email:      @auth_data.dig('info', 'email'),
          first_name: @auth_data.dig('info', 'first_name') || 'Google',
          last_name:  @auth_data.dig('info', 'last_name')  || 'User',
          provider:   @auth_data['provider'],
          uid:        @auth_data['uid'],
          oauth_token: @auth_data.dig('credentials', 'token'),
          password:   Devise.friendly_token,
          status:     :active
        )
      end

      user
    rescue StandardError => e
      Rails.logger.error "[OAuth] Failed: #{e.message}"
      nil
    end
  end
end