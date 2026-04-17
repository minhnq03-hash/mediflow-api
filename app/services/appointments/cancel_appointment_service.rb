# frozen_string_literal: true

module Appointments
  class CancelAppointmentService < ApplicationService
    def initialize(appointment:, cancelled_by:, reason: nil)
      @appointment  = appointment
      @cancelled_by = cancelled_by
      @reason       = reason
    end

    def call
      return failure(errors: 'Cannot cancel this appointment') unless cancellable?

      ActiveRecord::Base.transaction do
        @appointment.update!(status: :cancelled, cancel_reason: @reason)
        record_reputation_if_late unless doctor_cancellation?
        notify_parties
      end

      Rails.logger.info "[Appointment] Cancelled ##{@appointment.id} by user=#{@cancelled_by.id}"
      success(data: @appointment)
    end

    private

    def cancellable?
      %w[pending confirmed].include?(@appointment.status)
    end

    def doctor_cancellation?
      @cancelled_by.has_role?(:doctor)
    end

    def late_cancel?
      scheduled_at = @appointment.scheduled_date.to_time +
                     @appointment.scheduled_time.seconds_since_midnight.seconds
      scheduled_at < 24.hours.from_now
    end

    def record_reputation_if_late
      return unless late_cancel?
      Rails.logger.warn "[Appointment] Late cancel patient=#{@appointment.patient_id}"
    end

    def notify_parties
      AppointmentCancelledNotification.with(appointment: @appointment)
                                      .deliver_later(@appointment.patient)
    end
  end
end