# frozen_string_literal: true

FactoryBot.define do
  factory :room do
    association :clinic
    association :department
    sequence(:name)        { |n| "Room #{n}" }
    sequence(:room_number) { |n| format('%03d', n) }
    room_type  { :examination }  # ✅ dùng value đúng với enum
    status     { :available }
    deleted_at { nil }

    trait :occupied do
      status { :occupied }
    end

    trait :deleted do
      deleted_at { Time.current }
    end
  end
end