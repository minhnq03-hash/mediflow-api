# frozen_string_literal: true

class PatientProfile < ApplicationRecord
  # ─── Associations ──────────────────────────────
  belongs_to :user

  # ─── Validations ───────────────────────────────
  validates :blood_type, inclusion: {
    in: %w[A+ A- B+ B- AB+ AB- O+ O-],
    message: 'is not a valid blood type'
  }, allow_blank: true

  # ─── Delegations ───────────────────────────────
  delegate :full_name, :email, :phone, :date_of_birth, to: :user, prefix: false
end