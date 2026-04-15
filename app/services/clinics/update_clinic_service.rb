# frozen_string_literal: true

module Clinics
  class UpdateClinicService < ApplicationService
    def initialize(clinic:, params:, current_user:)
      @clinic       = clinic
      @params       = params
      @current_user = current_user
    end

    def call
      unless @clinic.update(@params)
        return failure(errors: @clinic.errors.full_messages)
      end

      Rails.logger.info "[Clinic] Updated id=#{@clinic.id} by user=#{@current_user.id}"
      success(data: @clinic)
    end
  end
end