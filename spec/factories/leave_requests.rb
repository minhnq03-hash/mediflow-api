# frozen_string_literal: true

FactoryBot.define do
  factory :leave_request do
    association :doctor_profile
    start_date { Date.current + 7.days }
    end_date   { Date.current + 8.days }
    reason     { 'Personal leave' }
    status     { :pending }

    trait :approved do
      status      { :approved }
      approved_at { Time.current }
    end

    trait :rejected do
      status { :rejected }
    end
  end
end