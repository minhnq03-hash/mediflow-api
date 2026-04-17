# frozen_string_literal: true

class AppointmentReminder2hJob < ApplicationJob
  queue_as :default

  def perform(appointment_id)
    appt = Appointment.find_by(id: appointment_id)
    return unless appt&.status_confirmed?

    AppointmentMailer.reminder_email(appt, '2 hours').deliver_now
    Rails.logger.info "[Reminder2h] appointment=#{appointment_id}"
  end
end