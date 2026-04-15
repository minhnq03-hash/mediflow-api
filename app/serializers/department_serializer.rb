# frozen_string_literal: true

class DepartmentSerializer < BaseSerializer
  fields :name,
         :code,
         :description,
         :status,
         :clinic_id

  view :detailed do
    fields :name,
           :code,
           :description,
           :status

    field :doctors_count do |dept|
      dept.doctor_profiles.status_active.count
    end
  end
end