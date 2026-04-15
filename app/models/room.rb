# frozen_string_literal: true
class Room < ApplicationRecord
  belongs_to :clinic
  belongs_to :department, optional: true

  validates :name, presence: true
  validates :room_number, presence: true,
                          uniqueness: { scope: :clinic_id }
  validates :status, presence: true

  enum :status, { available: 0, occupied: 1, maintenance: 2 }, prefix: true
  enum :room_type, { consultation: 0, examination: 1, treatment: 2 }, prefix: true

  scope :not_deleted, -> { where(deleted_at: nil) }
  scope :available_rooms, -> { status_available.not_deleted }
  scope :ordered, -> { order(:room_number) }
end