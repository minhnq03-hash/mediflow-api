# frozen_string_literal: true

FactoryBot.define do
  factory :service_catalog do
    association :clinic
    association :department
    sequence(:name) { |n| "Service #{n}" }
    description { 'Test service' }
    base_price  { 200_000 }
    duration    { 30 }
    status      { :active }
    deleted_at  { nil }

    trait :inactive do
      status { :inactive }
    end
  end
end