# frozen_string_literal: true

module Api
  module V1
    module Auth
      class TokensController < BaseController
        skip_before_action :authenticate_user!, raise: false

        # POST /api/v1/auth/refresh
        def refresh
          token = request.headers['Authorization']&.split(' ')&.last

          unless token
            return render_error(
              errors: ['Token is required'],
              status: :unauthorized,
              code:   'TOKEN_REQUIRED'
            )
          end

          result = Auth::RefreshTokenService.call(token: token)

          if result.success?
            response.headers['Authorization'] = "Bearer #{result.data[:token]}"
            render_success(
              data:    UserSerializer.render_as_hash(result.data[:user], view: :with_roles),
              message: 'Token refreshed successfully'
            )
          else
            render_error(
              errors: result.errors,
              status: :unauthorized,
              code:   'TOKEN_REFRESH_FAILED'
            )
          end
        end
      end
    end
  end
end