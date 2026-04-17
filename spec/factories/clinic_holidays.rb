# frozen_string_literal: true

FactoryBot.define do
  factory :clinic_holiday do
    association :clinic
    name         { "New Year's Day" }
    date         { Date.current + 30.days }
    recurring    { false }
    holiday_type { :one_time }
    deleted_at   { nil }

    trait :recurring do
      recurring    { true }
      holiday_type { :recurring }
    end
  end
end