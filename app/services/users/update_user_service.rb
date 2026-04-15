# frozen_string_literal: true

module Users
  class UpdateUserService < ApplicationService
    def initialize(user:, params:, current_user:)
      @user         = user
      @params       = params
      @current_user = current_user
    end

    def call
      unless @user.update(@params)
        return failure(errors: @user.errors.full_messages)
      end

      Rails.logger.info "[User] Updated id=#{@user.id} by user=#{@current_user.id}"
      success(data: @user)
    end
  end
end