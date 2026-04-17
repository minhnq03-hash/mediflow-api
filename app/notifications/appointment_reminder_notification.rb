# frozen_string_literal: true

class AppointmentReminderNotification < Noticed::Base
  deliver_by :database

  param :appointment

  def message
    appt = params[:appointment]
    "Reminder: You have an appointment on #{appt.scheduled_date.strftime('%d/%m/%Y')} at #{appt.scheduled_time.strftime('%H:%M')}."
  end
end