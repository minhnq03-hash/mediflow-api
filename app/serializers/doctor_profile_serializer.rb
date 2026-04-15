# frozen_string_literal: true
class DoctorProfileSerializer < BaseSerializer
  fields :specialization,
         :license_number,
         :years_of_experience,
         :education,
         :bio,
         :consultation_fee,
         :status,
         :clinic_id,
         :department_id

  field :doctor_name do |profile|
    profile.user.full_name
  end

  field :email do |profile|
    profile.user.email
  end
end