# frozen_string_literal: true

class ClinicWorkingHourSerializer < BaseSerializer
  fields :id, :clinic_id, :day_of_week, :open_time, :close_time,
         :slot_duration, :max_per_slot, :is_open

  field :day_name do |wh|
    ClinicWorkingHour::DAYS[wh.day_of_week]
  end
end