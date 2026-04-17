# frozen_string_literal: true

class NoShowCheckJob < ApplicationJob
  queue_as :default

  def perform
    cutoff = 30.minutes.ago

    Appointment.where(status: :confirmed)
               .where(scheduled_date: Date.current)
               .where('scheduled_time <= ?', cutoff.strftime('%H:%M:%S'))
               .where(checked_in_at: nil)
               .find_each do |appt|
      appt.update!(status: :no_show)
      track_no_show(appt)
      Rails.logger.info "[NoShow] appointment=#{appt.id} patient=#{appt.patient_id}"
    end
  end

  private

  def track_no_show(appt)
    appt.patient.increment!(:no_show_count) if appt.patient.respond_to?(:no_show_count)
    appt.update!(is_flagged: true) if appt.patient.respond_to?(:no_show_count) &&
                                      appt.patient.no_show_count >= 3
  end
end