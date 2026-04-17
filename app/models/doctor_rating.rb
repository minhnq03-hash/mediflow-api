# frozen_string_literal: true

class DoctorRating < ApplicationRecord
  belongs_to :doctor_profile
  belongs_to :patient,     class_name: 'User'
  belongs_to :appointment

  enum :status, { published: 'published', hidden: 'hidden' }, prefix: true
  after_commit :enqueue_refresh_doctor_profile_rating_cache

  validates :rating,  presence: true,
                      numericality: { only_integer: true, in: 1..5 }
  validates :appointment_id, uniqueness: { message: 'already has a rating' }

  validate :patient_owns_appointment
  validate :appointment_completed
  validate :patient_not_doctor

  scope :published, -> { status_published }
  scope :ordered,   -> { order(created_at: :desc) }

  def self.average_for(doctor_profile_id)
    where(doctor_profile_id:, status: :published)
      .average(:rating)
      &.round(1) || 0.0
  end

  private

  def patient_owns_appointment
    return unless appointment && patient_id
    unless appointment.patient_id == patient_id
      errors.add(:base, 'You can only rate your own appointments')
    end
  end

  def appointment_completed
    return unless appointment
    unless appointment.status_completed?
      errors.add(:base, 'You can only rate completed appointments')
    end
  end

  def patient_not_doctor
    return unless doctor_profile && patient_id
    if doctor_profile.user_id == patient_id
      errors.add(:base, 'Doctors cannot rate themselves')
    end
  end

  def enqueue_refresh_doctor_profile_rating_cache
    return unless doctor_profile_id
  
    Doctors::EnqueueRefreshRatingCacheService.call(
      doctor_profile_id: doctor_profile_id
    )
  end
end