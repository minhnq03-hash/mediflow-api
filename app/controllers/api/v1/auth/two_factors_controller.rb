# frozen_string_literal: true

module Api
  module V1
    module Auth
      class TwoFactorsController < BaseController
        # POST /api/v1/auth/2fa/generate
        def generate
          result = Auth::TwoFactorService.call(
            action: :generate,
            user:   current_user
          )

          if result.success?
            render_success(message: 'OTP sent to your email')
          else
            render_error(errors: result.errors)
          end
        end

        # POST /api/v1/auth/2fa/verify
        def verify
          result = Auth::TwoFactorService.call(
            action: :verify,
            user:   current_user,
            code:   params[:code]
          )

          if result.success?
            render_success(message: '2FA enabled successfully')
          else
            render_error(errors: result.errors)
          end
        end

        # DELETE /api/v1/auth/2fa/disable
        def disable
          result = Auth::TwoFactorService.call(
            action: :disable,
            user:   current_user
          )

          if result.success?
            render_success(message: '2FA disabled')
          else
            render_error(errors: result.errors)
          end
        end
      end
    end
  end
end