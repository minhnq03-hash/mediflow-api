# frozen_string_literal: true

module ApplicationCable
  class Connection < ActionCable::Connection::Base
    identified_by :current_user

    def connect
      self.current_user = find_verified_user
      logger.add_tags "ActionCable", "User #{current_user.id}"
    end

    private

    def find_verified_user
      token = request.params[:token] ||
              request.headers['Authorization']&.split(' ')&.last

      return reject_unauthorized_connection unless token

      decoded = JWT.decode(
        token,
        ENV.fetch('DEVISE_JWT_SECRET_KEY'),
        true,
        algorithm: 'HS256'
      ).first

      user = User.find_by(id: decoded['sub'])
      user || reject_unauthorized_connection
    rescue JWT::DecodeError => e
      Rails.logger.warn "[ActionCable] JWT decode failed: #{e.message}"
      reject_unauthorized_connection
    end
  end
end