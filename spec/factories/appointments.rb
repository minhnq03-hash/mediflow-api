# frozen_string_literal: true

FactoryBot.define do
  factory :appointment do
    association :clinic
    association :doctor_profile
    association :appointment_slot
    association :room
    patient        { association :user }
    scheduled_date { Date.current + 1.day }
    scheduled_time { '09:00' }
    status         { :pending }
    appointment_type { :scheduled }
    queue_number   { nil }
    checked_in_at  { nil }
    notes          { nil }
    is_flagged     { false }

    trait :confirmed do
      status { :confirmed }
    end

    trait :cancelled do
      status        { :cancelled }
      cancel_reason { 'Patient request' }
    end

    trait :walk_in do
      appointment_type  { :walk_in }
      appointment_slot  { nil }
      status            { :confirmed }
    end

    trait :no_show do
      status { :no_show }
    end

    trait :completed do
      status { :completed }
    end
  end
end