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

      # GET /api/v1/profile/login_history
      def login_history
        histories = current_user.login_histories
                                .order(sign_in_at: :desc, created_at: :desc)

        data = histories.map do |history|
          {
            id: history.id,
            ip_address: history.ip_address,
            user_agent: history.user_agent,
            browser: history.browser,
            os: history.os,
            device_type: history.device_type,
            sign_in_at: history.sign_in_at,
            sign_out_at: history.sign_out_at,
            created_at: history.created_at,
            updated_at: history.updated_at
          }
        end

        render_success(
          data: data,
          message: 'Login history retrieved'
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