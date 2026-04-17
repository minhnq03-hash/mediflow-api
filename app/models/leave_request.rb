# frozen_string_literal: true

class LeaveRequest < ApplicationRecord
  belongs_to :doctor_profile
  belongs_to :approved_by, class_name: 'User', optional: true

  enum :status, {
    pending:  'pending',
    approved: 'approved',
    rejected: 'rejected'
  }, prefix: true

  validates :start_date, presence: true
  validates :end_date,   presence: true
  validates :reason,     presence: true
  validate  :end_after_start
  validate  :no_overlap_with_existing

  scope :pending,  -> { status_pending }
  scope :approved, -> { status_approved }
  scope :for_date_range, ->(start_d, end_d) {
    where('start_date <= ? AND end_date >= ?', end_d, start_d)
  }

  def covers_date?(date)
    date.between?(start_date, end_date)
  end

  private

  def end_after_start
    return unless start_date && end_date
    errors.add(:end_date, 'must be on or after start date') if end_date < start_date
  end

  def no_overlap_with_existing
    return unless start_date && end_date && doctor_profile_id
    scope = self.class
                .where(doctor_profile_id:)
                .where.not(status: :rejected)
                .for_date_range(start_date, end_date)
    scope = scope.where.not(id:) if persisted?
    errors.add(:base, 'Overlaps with existing leave request') if scope.exists?
  end
end