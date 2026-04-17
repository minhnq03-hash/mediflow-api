# frozen_string_literal: true

class DoctorRatingSerializer < BaseSerializer
  fields :id, :doctor_profile_id, :rating, :comment, :status, :created_at

  field :patient_name do |r|
    r.patient.full_name
  end

  field :patient_avatar do |r|
    r.patient.avatar
  end
end