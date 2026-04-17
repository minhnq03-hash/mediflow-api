# frozen_string_literal: true

module Api
  module V1
    module Auth
      class SessionsController < Devise::SessionsController
        respond_to :json

        skip_before_action :authenticate_user!, raise: false
        skip_before_action :set_current_user,   raise: false
        skip_before_action :set_request_id,     raise: false
        skip_before_action :log_request,        raise: false

        # ✅ Bỏ override create - dùng super hoàn toàn
        # Devise tự handle authentication qua warden
        def create
          request.env['rack.session']&.clear 
          super do |resource|
            Rails.logger.info "[Auth] Sign in success: #{resource.email}"
            LoginHistory.log_sign_in(resource, request)
          end
        end

        def destroy
          LoginHistory.log_sign_out(current_user) if current_user
          Rails.logger.info "[Auth] Sign out"
          super
        end

        private

        # ✅ Devise gọi method này sau khi authenticate
        def respond_with(resource, _opts = {})
          if resource.persisted?
            render json: {
              success: true,
              message: 'Signed in successfully',
              data: UserSerializer.render_as_hash(resource, view: :with_roles)
            }, status: :ok
          else
            render json: {
              success: false,
              message: 'Invalid email or password',
              errors: ['Invalid email or password'],
              code: 'INVALID_CREDENTIALS'
            }, status: :unauthorized
          end
        end

        def respond_to_on_destroy
          render json: {
            success: true,
            message: 'Signed out successfully'
          }, status: :ok
        end
      end
    end
  end
end