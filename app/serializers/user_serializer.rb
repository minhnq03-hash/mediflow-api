# frozen_string_literal: true

class UserSerializer < BaseSerializer
  fields :email,
         :first_name,
         :last_name,
         :phone,
         :gender,
         :status,
         :date_of_birth,
         :clinic_id

  field :full_name do |user|
    user.full_name
  end

  field :avatar_url do |user|
    user.avatar.presence
  end

  view :with_roles do
    fields :email,
           :first_name,
           :last_name,
           :phone,
           :gender,
           :status,
           :clinic_id

    field :full_name do |user|
      user.full_name
    end

    field :roles do |user|
      user.roles.pluck(:name)
    end

    field :primary_role do |user|
      user.primary_role
    end
  end

  view :detailed do
    include_view :with_roles

    association :clinic, blueprint: ClinicSerializer

    field :doctor_profile do |user|
      if user.doctor?
        DoctorProfileSerializer.render_as_hash(user.doctor_profile)
      end
    end

    field :patient_profile do |user|
      if user.patient? && user.patient_profile.present?  # ✅ thêm nil check
        PatientProfileSerializer.render_as_hash(user.patient_profile)
      end
    end

    field :last_sign_in_at do |user|
      user.last_sign_in_at&.iso8601
    end

    field :sign_in_count
  end
end