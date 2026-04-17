# frozen_string_literal: true

module Doctors
  class CreateLeaveRequestService < ApplicationService
    def initialize(doctor_profile:, params:)
      @doctor = doctor_profile
      @params = params
    end

    def call
      leave = @doctor.leave_requests.build(@params)
      return failure(errors: leave.errors.full_messages) unless leave.save

      Rails.logger.info "[LeaveRequest] Created doctor=#{@doctor.id} #{@params[:start_date]}→#{@params[:end_date]}"
      success(data: leave)
    end
  end
end