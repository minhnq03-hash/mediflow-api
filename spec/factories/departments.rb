# frozen_string_literal: true

FactoryBot.define do
  factory :department do
    association :clinic
    name        { Faker::Lorem.unique.word.capitalize + ' Department' }
    code        { Faker::Alphanumeric.unique.alphanumeric(number: 4).upcase }
    description { Faker::Lorem.sentence }
    status      { :active }
    deleted_at  { nil }

    trait :inactive do
      status { :inactive }
    end

    trait :deleted do
      deleted_at { Time.current }
    end
  end
end