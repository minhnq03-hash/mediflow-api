# frozen_string_literal: true

class ClinicWorkingHour < ApplicationRecord
  belongs_to :clinic

  enum :day_of_week, {
    sunday:    0,
    monday:    1,
    tuesday:   2,
    wednesday: 3,
    thursday:  4,
    friday:    5,
    saturday:  6
  }

  validates :day_of_week, presence: true,
                          uniqueness: { scope: :clinic_id }
  # ❌ XÓA DÒNG inclusion: { in: 0..6 }
  # Enum tự handle validation rồi!

  validates :open_time,  presence: true
  validates :close_time, presence: true
  validate  :close_time_after_open_time

  scope :working_days, -> { where(is_closed: false) }
  scope :ordered,      -> { order(:day_of_week) }

  private

  def close_time_after_open_time
    return if is_closed
    return unless open_time && close_time

    if close_time <= open_time
      errors.add(:close_time, 'must be after open time')
    end
  end
end