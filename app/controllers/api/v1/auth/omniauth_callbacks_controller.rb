# frozen_string_literal: true

module Api
  module V1
    module Auth
      class OmniauthCallbacksController < Devise::OmniauthCallbacksController
        skip_before_action :authenticate_user!, raise: false
        skip_before_action :set_current_user,   raise: false
        skip_before_action :set_request_id,     raise: false
        skip_before_action :log_request,        raise: false

        def google_oauth2
          result = Auth::OauthService.call(
            auth_data: request.env['omniauth.auth']
          )

          if result.success?
            user  = result.data
            token = generate_jwt(user)

            Rails.logger.info "[OAuth] Google sign in: #{user.email}"

            render json: {
              success: true,
              message: 'Signed in with Google successfully',
              data:    UserSerializer.render_as_hash(user, view: :with_roles),
              token:   token
            }, status: :ok
          else
            render json: {
              success: false,
              message: 'Google authentication failed',
              errors:  result.errors,
              code:    'OAUTH_FAILED'
            }, status: :unauthorized
          end
        end

        def failure
          render json: {
            success: false,
            message: 'OAuth authentication failed',
            code:    'OAUTH_FAILED'
          }, status: :unauthorized
        end

        private

        def generate_jwt(user)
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
  end
end