# frozen_string_literal: true

class AppointmentSlotSerializer < BaseSerializer
  fields :id, :doctor_profile_id, :slot_date, :start_time, :end_time,
         :status, :max_capacity, :booked_count

  field :remaining do |slot|
    slot.max_capacity - slot.booked_count
  end

  field :start_time do |slot|
    slot.start_time.strftime('%H:%M')
  end
  
  field :end_time do |slot|
    slot.end_time.strftime('%H:%M')
  end
end