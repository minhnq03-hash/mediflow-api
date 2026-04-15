# frozen_string_literal: true

class DoctorProfile < ApplicationRecord
  include PgSearch::Model

  # ─── Associations ──────────────────────────────
  belongs_to :user
  belongs_to :clinic
  belongs_to :department, optional: true

  # ─── Validations ───────────────────────────────
  validates :specialization, presence: true
  validates :license_number, uniqueness: true, allow_blank: true
  validates :consultation_fee, numericality: { greater_than_or_equal_to: 0 }
  validates :years_of_experience, numericality: { greater_than_or_equal_to: 0 }

  # ─── Enums ─────────────────────────────────────
  enum :status, {
    active: 0,
    inactive: 1,
    on_leave: 2
  }, prefix: true

  # ─── Search ────────────────────────────────────
  pg_search_scope :search_doctors,
                  associated_against: {
                    user: %i[first_name last_name email]
                  },
                  against: %i[specialization bio],
                  using: { tsearch: { prefix: true } }

  # ─── Scopes ────────────────────────────────────
  scope :active_doctors, -> { status_active }
  scope :by_specialization, ->(spec) { where(specialization: spec) }
  scope :ordered, -> { joins(:user).order('users.last_name ASC') }

  # ─── Delegations ───────────────────────────────
  delegate :full_name, :email, :phone, :avatar, to: :user, prefix: false
end