# frozen_string_literal: true

module Api
  module V1
    class ProfileController < BaseController
      # GET /api/v1/profile/me
      def me
        render_success(
          data: UserSerializer.render_as_hash(current_user, view: :with_roles),
          message: 'Profile retrieved'
        )
      end

      # PATCH /api/v1/profile/update
      def update
        if current_user.update(profile_params)
          Rails.logger.info "[Profile] Updated: #{current_user.id}"
          render_success(
            data: UserSerializer.render_as_hash(current_user, view: :with_roles),
            message: 'Profile updated successfully'
          )
        else
          render_error(
            errors: current_user.errors.full_messages,
            message: 'Profile update failed'
          )
        end
      end

      # PATCH /api/v1/profile/change_password
      def change_password
        unless current_user.valid_password?(params[:current_password])
          return render_error(
            errors: ['Current password is incorrect'],
            status: :unauthorized,
            code: 'INVALID_PASSWORD'
          )
        end

        if current_user.update(password: params[:password], password_confirmation: params[:password_confirmation])
          render_success(message: 'Password changed successfully')
        else
          render_error(errors: current_user.errors.full_messages)
        end
      end

      private

      def profile_params
        params.require(:user).permit(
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