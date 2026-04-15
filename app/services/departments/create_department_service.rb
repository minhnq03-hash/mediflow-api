# frozen_string_literal: true

module Departments
  class CreateDepartmentService < ApplicationService
    def initialize(clinic:, params:, current_user:)
      @clinic       = clinic
      @params       = params
      @current_user = current_user
    end

    def call
      department = @clinic.departments.new(@params)

      unless department.save
        return failure(errors: department.errors.full_messages)
      end

      Rails.logger.info "[Department] Created id=#{department.id}"
      success(data: department)
    end
  end
end