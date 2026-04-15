# frozen_string_literal: true

module Clinics
  class CreateClinicService < ApplicationService
    def initialize(params:, current_user:)
      @params       = params
      @current_user = current_user
    end

    def call
      clinic = Clinic.new(@params)

      unless clinic.save
        return failure(errors: clinic.errors.full_messages)
      end

      Rails.logger.info "[Clinic] Created id=#{clinic.id} by user=#{@current_user.id}"
      success(data: clinic)
    end
  end
end