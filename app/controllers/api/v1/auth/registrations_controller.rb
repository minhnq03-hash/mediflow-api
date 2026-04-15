# frozen_string_literal: true

module Api
  module V1
    module Auth
      class RegistrationsController < Devise::RegistrationsController
        respond_to :json
        skip_before_action :authenticate_user!, raise: false
        skip_before_action :set_current_user,   raise: false
        skip_before_action :set_request_id,     raise: false
        # POST /api/v1/auth/sign_up
        def create
          build_resource(sign_up_params)

          if resource.save
            Rails.logger.info "[Auth] New registration: #{resource.email}"
            render json: {
              success: true,
              message: 'Registration successful. Please check your email to verify.',
              data: UserSerializer.render_as_hash(resource, view: :with_roles)
            }, status: :created
          else
            Rails.logger.warn "[Auth] Registration failed: #{resource.errors.full_messages}"
            render json: {
              success: false,
              message: 'Registration failed',
              errors: resource.errors.full_messages,
              code: 'VALIDATION_ERROR'
            }, status: :unprocessable_entity
          end
        end

        private

        def sign_up_params
          params.require(:user).permit(
            :email,
            :password,
            :password_confirmation,
            :first_name,
            :last_name,
            :phone,
            :date_of_birth,
            :gender
          )
        end
      end
    end
  end
end