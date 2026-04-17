# frozen_string_literal: true

class AppointmentSerializer < BaseSerializer
  fields :id, :clinic_id, :doctor_profile_id, :patient_id,
         :scheduled_date, :scheduled_time, :status, :appointment_type,
         :queue_number, :checked_in_at, :notes, :cancel_reason, :is_flagged,
         :created_at, :updated_at

  association :doctor_profile, blueprint: DoctorProfileSerializer
  association :service_catalog, blueprint: ServiceCatalogSerializer
end