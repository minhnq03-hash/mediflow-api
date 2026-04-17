# frozen_string_literal: true

class Room < ApplicationRecord
  belongs_to :clinic
  belongs_to :department, optional: true
  has_many   :doctor_schedules
  has_many   :appointment_slots
  has_many   :appointments

  # Phase 1 dùng integer enum
  enum :room_type, { examination: 0, surgery: 1, lab: 2 }, prefix: true
  enum :status,    { available: 0, occupied: 1, maintenance: 2 }, prefix: true

  validates :name,      presence: true
  validates :room_type, presence: true
  validates :status,    presence: true
  validates :name, uniqueness: { scope: :clinic_id }

  scope :not_deleted, -> { where(deleted_at: nil) }
  scope :available,   -> { not_deleted.status_available }
  scope :ordered,     -> { order(:name) }

  def soft_delete! = update!(deleted_at: Time.current)
end