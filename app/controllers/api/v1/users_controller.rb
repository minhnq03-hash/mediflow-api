# frozen_string_literal: true

module Api
  module V1
    class UsersController < BaseController
      before_action :set_user, only: %i[show update destroy assign_role remove_role]

      # GET /api/v1/users
      def index
        authorize User

        users = policy_scope(User)
                .not_deleted
                .includes(:roles, :clinic, :doctor_profile, :patient_profile)

        users = filter_users(users)

        render_paginated(users, serializer: UserSerializer, view: :with_roles)
      end

      # GET /api/v1/users/:id
      def show
        authorize @user
        render_success(
          data: UserSerializer.render_as_hash(@user, view: :detailed)
        )
      end

      # PATCH /api/v1/users/:id
      def update
        authorize @user

        if @user.update(user_params)
          Rails.logger.info "[User] Updated: #{@user.id} by Admin: #{current_user.id}"
          render_success(
            data: UserSerializer.render_as_hash(@user, view: :with_roles),
            message: 'User updated successfully'
          )
        else
          render_error(errors: @user.errors.full_messages)
        end
      end

      # DELETE /api/v1/users/:id
      def destroy
        authorize @user
        @user.soft_delete!
        Rails.logger.info "[User] Soft deleted: #{@user.id} by Admin: #{current_user.id}"
        render_success(message: 'User deleted successfully')
      end

      # POST /api/v1/users/:id/assign_role
      def assign_role
        authorize @user, :manage?

        role_name = params[:role]
        unless User::VALID_ROLES.include?(role_name)
          return render_error(
            errors: ["Invalid role: #{role_name}"],
            code: 'INVALID_ROLE'
          )
        end

        @user.add_role(role_name)
        Rails.logger.info "[User] Role assigned: #{role_name} to User: #{@user.id}"
        render_success(
          data: UserSerializer.render_as_hash(@user, view: :with_roles),
          message: "Role '#{role_name}' assigned successfully"
        )
      end

      # DELETE /api/v1/users/:id/remove_role
      def remove_role
        authorize @user, :manage?

        @user.remove_role(params[:role])
        render_success(message: "Role removed successfully")
      end

      private

      def set_user
        @user = User.not_deleted.find(params[:id])
      end

      def user_params
        params.require(:user).permit(
          :first_name,
          :last_name,
          :phone,
          :date_of_birth,
          :gender,
          :status,
          :clinic_id
        )
      end

      def filter_users(users)
        users = users.where(clinic_id: params[:clinic_id]) if params[:clinic_id].present?
        users = users.where(status: params[:status]) if params[:status].present?

        if params[:role].present?
          users = users.joins(:roles).where(roles: { name: params[:role] })
        end

        if params[:q].present?
          users = users.where(
            "users.first_name ILIKE :q OR users.last_name ILIKE :q OR users.email ILIKE :q",
            q: "%#{params[:q]}%"
          )
        end

        users.order(created_at: :desc)
      end
    end
  end
end