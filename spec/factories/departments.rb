# frozen_string_literal: true

FactoryBot.define do
  factory :department do
    association :clinic
    sequence(:name) { |n| "Department #{n}" }
    sequence(:code) { |n| "DEPT#{n.to_s.rjust(3, '0')}" }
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