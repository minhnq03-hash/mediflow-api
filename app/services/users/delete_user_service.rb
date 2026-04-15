# frozen_string_literal: true

module Users
  class DeleteUserService < ApplicationService
    def initialize(user:, current_user:)
      @user         = user
      @current_user = current_user
    end

    def call
      if @user == @current_user
        return failure(errors: ['Cannot delete your own account'])
      end

      @user.soft_delete!
      Rails.logger.info "[User] Deleted id=#{@user.id}"
      success(data: @user)
    end
  end
end