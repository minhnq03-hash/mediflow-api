# frozen_string_literal: true

class DoctorLeaveNotification < Noticed::Base
  deliver_by :database

  param :appointment
  param :leave

  def message
    "Your appointment on #{params[:appointment].scheduled_date.strftime('%d/%m/%Y')} was cancelled due to doctor's leave."
  end
end