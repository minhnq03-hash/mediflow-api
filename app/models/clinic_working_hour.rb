# frozen_string_literal: true

class ClinicWorkingHour < ApplicationRecord
  belongs_to :clinic

  DAYS = %w[Sunday Monday Tuesday Wednesday Thursday Friday Saturday].freeze

  validates :day_of_week,   presence: true,
                            inclusion: { in: 0..6 },
                            uniqueness: { scope: :clinic_id }
  validates :open_time,     presence: true
  validates :close_time,    presence: true
  validates :slot_duration, inclusion: { in: [15, 20, 30, 45, 60] }
  validates :max_per_slot,  numericality: { greater_than: 0 }
  validate  :close_after_open

  scope :open_days, -> { where(is_open: true) }
  scope :ordered,   -> { order(:day_of_week) }

  def day_name = DAYS[day_of_week]

  def slots_for_day
    return [] unless is_open

    current = open_time
    [].tap do |slots|
      while current < close_time
        slot_end = [current + slot_duration.minutes, close_time].min
        slots << { start: current, end: slot_end }
        current += slot_duration.minutes
      end
    end
  end

  private

  def close_after_open
    return unless is_open && open_time && close_time
    errors.add(:close_time, 'must be after open time') if close_time <= open_time
  end
end