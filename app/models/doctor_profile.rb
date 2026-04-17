# frozen_string_literal: true

class DoctorProfile < ApplicationRecord
  include PgSearch::Model

  # ─── Associations ──────────────────────────────
  belongs_to :user
  belongs_to :clinic
  belongs_to :department, optional: true
  has_many :leave_requests, dependent: :destroy
  has_many :doctor_schedules,  dependent: :destroy  # ← THÊM
  has_many :appointment_slots, dependent: :destroy  # ← THÊM
  has_many :appointments,      dependent: :destroy  # ← THÊM
  has_many :doctor_ratings, dependent: :destroy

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

  def average_rating
    DoctorRating.average_for(id)
  end
  
  def total_ratings
    doctor_ratings.published.count
  end

  def refresh_rating_cache!
    published_ratings = doctor_ratings.published

    update_columns(
      average_rating_cached: published_ratings.average(:rating).to_f.round(2),
      total_ratings_cached: published_ratings.count,
      updated_at: Time.current
    )
  end

  def statistics
    appointments_scope = appointments
    grouped_counts     = appointments_scope.group(:status).count
  
    completed_count = grouped_counts['completed'] || 0
    cancelled_count = grouped_counts['cancelled'] || 0
    no_show_count   = grouped_counts['no_show'] || 0
  
    total_for_rate = completed_count + cancelled_count + no_show_count
  
    {
      total_patients: appointments_scope.status_completed.distinct.count(:patient_id),
      total_appointments: appointments_scope.count,
      completed_count: completed_count,
      cancelled_count: cancelled_count,
      no_show_count: no_show_count,
      completion_rate: total_for_rate.positive? ? (completed_count.to_f / total_for_rate * 100).round(1) : 0.0,
      average_rating: average_rating,
      total_ratings: total_ratings,
      total_revenue: completed_count * consultation_fee
    }
  end
end