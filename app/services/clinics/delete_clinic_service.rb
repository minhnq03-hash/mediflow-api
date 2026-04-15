# frozen_string_literal: true

module Clinics
  class DeleteClinicService < ApplicationService
    def initialize(clinic:, current_user:)
      @clinic       = clinic
      @current_user = current_user
    end

    def call
      @clinic.soft_delete!
      Rails.logger.info "[Clinic] Deleted id=#{@clinic.id} by user=#{@current_user.id}"
      success(data: @clinic)
    end
  end
end