# frozen_string_literal: true

class ClinicSerializer < BaseSerializer
  fields :name,
         :slug,
         :phone,
         :email,
         :address,
         :city,
         :status,
         :description

  field :logo_url do |clinic|
    clinic.logo.presence
  end

  view :detailed do
    fields :name,
           :slug,
           :phone,
           :email,
           :address,
           :city,
           :status,
           :description,
           :settings

    field :logo_url do |clinic|
      clinic.logo.presence
    end

    field :departments_count do |clinic|
      clinic.departments.not_deleted.count
    end

    field :doctors_count do |clinic|
      clinic.doctors_count
    end

    association :departments, blueprint: DepartmentSerializer
  end
end