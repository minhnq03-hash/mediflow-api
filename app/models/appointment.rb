# frozen_string_literal: true

class Appointment < ApplicationRecord
  belongs_to :clinic
  belongs_to :doctor_profile
  belongs_to :patient,           class_name: 'User'
  belongs_to :appointment_slot,  optional: true
  belongs_to :room,              optional: true
  belongs_to :service_catalog,   optional: true

  has_one :medical_record
  has_one :bill

  enum :status, {
    pending:     'pending',
    confirmed:   'confirmed',
    in_progress: 'in_progress',
    completed:   'completed',
    cancelled:   'cancelled',
    no_show:     'no_show'
  }, prefix: true

  enum :appointment_type, {
    scheduled: 'scheduled',
    walk_in:   'walk_in'
  }, prefix: true

  validates :scheduled_date, presence: true
  validates :scheduled_time, presence: true
  validate  :scheduled_in_future,       on: :create, if: :appointment_type_scheduled?
  validate  :patient_no_double_booking, on: :create
  validate  :patient_not_flagged,       on: :create

  scope :upcoming,    -> { where('scheduled_date >= ?', Date.current) }
  scope :today,       -> { where(scheduled_date: Date.current) }
  scope :for_doctor,  ->(id) { where(doctor_profile_id: id) }
  scope :for_patient, ->(id) { where(patient_id: id) }
  scope :for_clinic,  ->(id) { where(clinic_id: id) }
  scope :ordered,     -> { order(:scheduled_date, :scheduled_time) }

  after_update :handle_slot_on_cancel, if: :saved_change_to_status?

  private

  def scheduled_in_future
    return unless scheduled_date && scheduled_time
  
    # ✅ Convert UTC time sang local trước khi tính
    local_time = scheduled_time.in_time_zone(Time.zone)
    scheduled_at = scheduled_date.to_time.in_time_zone +
                   local_time.seconds_since_midnight.seconds
  
    errors.add(:scheduled_date, 'must be in the future') if scheduled_at < 2.hours.from_now
  end

  def patient_no_double_booking
    return unless patient_id && scheduled_date && scheduled_time
    conflict = self.class
                   .where(patient_id:, scheduled_date:, scheduled_time:)
                   .where.not(status: %w[cancelled no_show])
    errors.add(:base, 'Patient already has an appointment at this time') if conflict.exists?
  end

  def patient_not_flagged
    return unless patient
    # ✅ dùng column is_flagged thực tế trên users table
    errors.add(:base, 'Patient account is flagged. Please contact admin.') if patient.is_flagged
  end

  def handle_slot_on_cancel
    return unless status_cancelled? || status_no_show?
    appointment_slot&.with_lock do
      appointment_slot.decrement!(:booked_count)
      appointment_slot.release! unless appointment_slot.full?
    end
  end
end