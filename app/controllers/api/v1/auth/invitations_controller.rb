# frozen_string_literal: true

module Api
  module V1
    module Auth
      class InvitationsController < BaseController
        skip_before_action :authenticate_user!, only: %i[validate accept]

        def create
          result = Users::InviteStaffService.call(
            clinic:      current_user.clinic,
            params:      invitation_params,
            invited_by:  current_user
          )
          result.success? ? render_success(message: 'Invitation sent', status: :created)
                          : render_error(errors: result.errors)
        end

        def validate
          user = User.find_by(invitation_token: params[:token])
          if user&.invitation_pending? && !user.invitation_expired?
            render_success(data: { email: user.email, name: user.full_name })
          else
            render_error(errors: 'Invalid or expired invitation', status: :unprocessable_entity)
          end
        end

        def accept
          result = Users::AcceptInvitationService.call(
            token:                 params[:token],
            password:              params[:password],
            password_confirmation: params[:password_confirmation]
          )
          result.success? ? render_success(message: 'Account activated successfully')
                          : render_error(errors: result.errors)
        end

        private

        def invitation_params
          params.require(:invitation).permit(:email, :first_name, :last_name, :role)
        end
      end
    end
  end
end