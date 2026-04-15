# frozen_string_literal: true

FactoryBot.define do
  factory :room do
    association :clinic
    association :department
    name        { "Room #{Faker::Number.number(digits: 3)}" }
    room_number { Faker::Alphanumeric.unique.alphanumeric(number: 3).upcase }
    room_type   { :consultation }
    status      { :available }
    deleted_at  { nil }

    trait :occupied do
      status { :occupied }
    end

    trait :deleted do
      deleted_at { Time.current }
    end
  end
end