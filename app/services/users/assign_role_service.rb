# frozen_string_literal: true

module Users
  class AssignRoleService < ApplicationService
    def initialize(user:, role:, current_user:)
      @user         = user
      @role         = role
      @current_user = current_user
    end

    def call
      unless User::VALID_ROLES.include?(@role)
        return failure(errors: ["Invalid role: #{@role}"])
      end

      if @user.has_role?(@role)
        return failure(errors: ["User already has role: #{@role}"])
      end

      @user.add_role(@role)
      Rails.logger.info "[User] Role=#{@role} assigned to user=#{@user.id}"
      success(data: @user)
    end
  end
end