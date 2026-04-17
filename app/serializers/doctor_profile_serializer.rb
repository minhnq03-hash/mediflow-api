# frozen_string_literal: true

class DoctorProfileSerializer < BaseSerializer
  fields :id,
         :specialization,
         :license_number,
         :years_of_experience,
         :education,
         :bio,
         :consultation_fee,
         :status,
         :clinic_id,
         :department_id

  field :full_name do |profile|  # ✅ đổi doctor_name → full_name
    profile.user.full_name
  end

  field :email do |profile|
    profile.user.email
  end

  field :phone do |profile|
    profile.user.phone
  end
end