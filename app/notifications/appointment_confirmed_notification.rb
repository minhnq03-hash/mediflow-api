# frozen_string_literal: true

class AppointmentConfirmedNotification < Noticed::Base
  deliver_by :database

  param :appointment

  def message
    appt = params[:appointment]
    "Your appointment on #{appt.scheduled_date.strftime('%d/%m/%Y')} at #{appt.scheduled_time.strftime('%H:%M')} is confirmed."
  end
end