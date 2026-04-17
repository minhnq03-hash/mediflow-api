# frozen_string_literal: true

FactoryBot.define do
  factory :doctor_schedule do
    association :doctor_profile
    association :room
    day_of_week    { 1 }
    start_time     { '08:00' }
    end_time       { '17:00' }
    max_patients   { 16 }
    effective_from { Date.current }
    effective_to   { nil }
    is_active      { true }

    trait :inactive do
      is_active { false }
    end
  end
end