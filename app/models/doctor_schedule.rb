# frozen_string_literal: true

class DoctorSchedule < ApplicationRecord
  belongs_to :doctor_profile
  belongs_to :room, optional: true

  DAYS = %w[Sunday Monday Tuesday Wednesday Thursday Friday Saturday].freeze

  validates :day_of_week, presence: true, inclusion: { in: 0..6 }
  validates :start_time,  presence: true
  validates :end_time,    presence: true
  validates :max_patients,presence: true, numericality: { greater_than: 0 }
  validates :effective_from, presence: true
  validate  :end_after_start
  validate  :within_clinic_working_hours

  scope :active,   -> { where(is_active: true) }
  scope :for_day,  ->(day) { active.where(day_of_week: day) }
  scope :current,  -> { active.where('effective_from <= ? AND (effective_to IS NULL OR effective_to >= ?)', Date.current, Date.current) }

  def day_name = DAYS[day_of_week]

  private

  def end_after_start
    return unless start_time && end_time
    errors.add(:end_time, 'must be after start time') if end_time <= start_time
  end

  def within_clinic_working_hours
    return unless start_time && end_time && doctor_profile

    wh = doctor_profile.clinic.clinic_working_hours.find_by(day_of_week:)
    return errors.add(:day_of_week, 'clinic is closed on this day') unless wh&.is_open

    if start_time < wh.open_time || end_time > wh.close_time
      errors.add(:base, "Schedule must be within clinic hours (#{wh.open_time.strftime('%H:%M')}-#{wh.close_time.strftime('%H:%M')})")
    end
  end
end