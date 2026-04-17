# frozen_string_literal: true

module Appointments
  class ConfirmAppointmentService < ApplicationService
    def initialize(appointment:)
      @appointment = appointment
    end

    def call
      return failure(errors: 'Only pending appointments can be confirmed') unless @appointment.status_pending?

      @appointment.update!(status: :confirmed)
      AppointmentConfirmedNotification.with(appointment: @appointment)
                                      .deliver_later(@appointment.patient)

      Rails.logger.info "[Appointment] Confirmed ##{@appointment.id}"
      success(data: @appointment)
    end
  end
end