# frozen_string_literal: true

module Api
  module V1
    module Auth
      class PasswordsController < Devise::PasswordsController
        respond_to :json
        skip_before_action :authenticate_user!, raise: false
        skip_before_action :set_current_user,   raise: false
        skip_before_action :set_request_id,     raise: false
        # POST /api/v1/auth/password - send reset email
        def create
          self.resource = resource_class.send_reset_password_instructions(resource_params)

          if successfully_sent?(resource)
            render json: {
              success: true,
              message: 'Password reset instructions sent to your email'
            }, status: :ok
          else
            render json: {
              success: false,
              errors: resource.errors.full_messages,
              code: 'EMAIL_NOT_FOUND'
            }, status: :unprocessable_entity
          end
        end

        # PUT /api/v1/auth/password - reset password
        def update
          self.resource = resource_class.reset_password_by_token(resource_params)

          if resource.errors.empty?
            render json: {
              success: true,
              message: 'Password updated successfully'
            }, status: :ok
          else
            render json: {
              success: false,
              errors: resource.errors.full_messages,
              code: 'RESET_FAILED'
            }, status: :unprocessable_entity
          end
        end

        private

        def resource_params
          params.require(:user).permit(:email, :password, :password_confirmation, :reset_password_token)
        end
      end
    end
  end
end