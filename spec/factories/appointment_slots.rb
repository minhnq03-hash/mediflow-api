# frozen_string_literal: true

FactoryBot.define do
  factory :appointment_slot do
    association :doctor_profile
    association :room
    slot_date    { Date.current + 1.day }
    start_time   { '08:00' }
    end_time     { '08:30' }
    status       { :available }
    max_capacity { 1 }
    booked_count { 0 }
    held_until   { nil }

    trait :held do
      status     { :held }
      held_until { 10.minutes.from_now }
    end

    trait :booked do
      status       { :booked }
      booked_count { 1 }
    end

    trait :blocked do
      status { :blocked }
    end

    trait :full do
      booked_count { 1 }
      max_capacity { 1 }
      status       { :booked }
    end
  end
end