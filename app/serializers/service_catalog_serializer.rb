# frozen_string_literal: true

class ServiceCatalogSerializer < BaseSerializer
  fields :id, :clinic_id, :department_id, :name, :description,
         :base_price, :duration, :status
end