# frozen_string_literal: true

class PatientProfileSerializer < BaseSerializer
  fields :blood_type,
         :allergies,
         :chronic_diseases,
         :emergency_contact_name,
         :emergency_contact_phone,
         :insurance_number,
         :insurance_provider,
         :notes
end