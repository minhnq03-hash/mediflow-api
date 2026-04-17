# frozen_string_literal: true

class GenerateSlotsJob < ApplicationJob
  queue_as :default

  # Chạy daily: generate slots 30 ngày tới cho tất cả active doctors
  def perform(days_ahead: 30)
    target_date = Date.current + days_ahead.days

    DoctorProfile.joins(:doctor_schedules)
                 .where(doctor_schedules: { is_active: true })
                 .distinct
                 .find_each do |doctor|
      Doctors::GenerateSlotsService.call(doctor_profile: doctor, date: target_date)
    end

    Rails.logger.info "[GenerateSlotsJob] Generated slots for #{target_date}"
  end
end