# frozen_string_literal: true

class ClinicHolidaySerializer < BaseSerializer
  fields :id, :clinic_id, :name, :date, :recurring, :holiday_type, :notes
end