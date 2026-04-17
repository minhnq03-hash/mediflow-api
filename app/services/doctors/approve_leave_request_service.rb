# frozen_string_literal: true

module Doctors
  class ApproveLeaveRequestService < ApplicationService
    def initialize(leave_request:, admin:, note: nil)
      @leave   = leave_request
      @admin   = admin
      @note    = note
    end

    def call
      return failure(errors: 'Only pending requests can be approved') unless @leave.status_pending?

      ActiveRecord::Base.transaction do
        @leave.update!(status: :approved, approved_by: @admin, approved_at: Time.current, admin_note: @note)
        block_slots_for_leave
        notify_affected_patients
      end

      Rails.logger.info "[LeaveRequest] Approved id=#{@leave.id} by admin=#{@admin.id}"
      success(data: @leave)
    end

    private

    def block_slots_for_leave
      (@leave.start_date..@leave.end_date).each do |date|
        AppointmentSlot.for_doctor(@leave.doctor_profile_id)
                       .for_date(date)
                       .update_all(status: :blocked)
      end
    end

    def notify_affected_patients
      affected = Appointment
                   .for_doctor(@leave.doctor_profile_id)
                   .where(scheduled_date: @leave.start_date..@leave.end_date)
                   .where(status: %w[pending confirmed])

      affected.each do |appt|
        appt.update!(status: :cancelled, cancel_reason: 'Doctor on approved leave')
        DoctorLeaveNotification.with(appointment: appt, leave: @leave)
                               .deliver_later(appt.patient)
      end
    end
  end
end