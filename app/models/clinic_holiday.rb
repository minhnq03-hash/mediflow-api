# frozen_string_literal: true

class ClinicHoliday < ApplicationRecord
  belongs_to :clinic

  enum :holiday_type, { one_time: 'one_time', recurring: 'recurring' }, prefix: true

  validates :name, presence: true
  validates :date, presence: true
  validate  :no_duplicate_holiday

  scope :not_deleted, -> { where(deleted_at: nil) }
  scope :upcoming, -> {
    not_deleted.where(
      'date >= ? OR recurring = true', Date.current
    ).order(:date)
  }
  scope :for_year,    ->(year) { not_deleted.where('EXTRACT(year FROM date) = ?', year) }

  def self.holiday_on?(date, clinic_id)
    not_deleted.where(clinic_id: clinic_id)
               .where(
                 'date = ? OR (recurring = true AND EXTRACT(month FROM date) = ? AND EXTRACT(day FROM date) = ?)',
                 date, date.month, date.day
               ).exists?
  end

  def soft_delete! = update!(deleted_at: Time.current)

  private

  def no_duplicate_holiday
    scope = self.class.not_deleted.where(clinic_id:, date:)
    scope = scope.where.not(id:) if persisted?
    errors.add(:date, 'already has a holiday on this date') if scope.exists?
  end
end