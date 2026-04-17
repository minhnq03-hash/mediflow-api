# frozen_string_literal: true

class AppointmentReminder24hJob < ApplicationJob
  queue_as :default

  def perform(appointment_id)
    appt = Appointment.find_by(id: appointment_id)
    return unless appt&.status_confirmed?

    AppointmentMailer.reminder_email(appt, '24 hours').deliver_now
    AppointmentReminderNotification.with(appointment: appt).deliver_later(appt.patient)
    Rails.logger.info "[Reminder24h] appointment=#{appointment_id}"
  end
end