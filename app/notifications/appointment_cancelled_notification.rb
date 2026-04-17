# frozen_string_literal: true

class AppointmentCancelledNotification < Noticed::Base
  deliver_by :database

  param :appointment

  def message
    "Your appointment on #{params[:appointment].scheduled_date.strftime('%d/%m/%Y')} has been cancelled."
  end
end