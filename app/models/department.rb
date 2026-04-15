# frozen_string_literal: true

class Department < ApplicationRecord
  include Statusable

  # ─── Associations ──────────────────────────────
  belongs_to :clinic
  has_many :doctor_profiles, dependent: :nullify

  # ─── Validations ───────────────────────────────
  validates :name, presence: true, length: { minimum: 2, maximum: 100 }
  validates :code, uniqueness: { scope: :clinic_id }, allow_blank: true

  # ─── Enums ─────────────────────────────────────
  enum :status, { active: 0, inactive: 1 }, prefix: true

  # ─── Scopes ────────────────────────────────────
  scope :not_deleted, -> { where(deleted_at: nil) }
  scope :ordered, -> { order(:name) }
end