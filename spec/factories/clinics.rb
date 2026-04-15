# frozen_string_literal: true

FactoryBot.define do
  factory :clinic do
    name        { Faker::Company.name }
    phone       { "02#{Faker::Number.number(digits: 8)}" }
    email       { Faker::Internet.email }
    address     { Faker::Address.street_address }
    city        { 'Ho Chi Minh City' }
    status      { :active }
    settings    { {} }
    deleted_at  { nil }

    # ✅ Không set slug - để model tự generate
    trait :inactive do
      status { :inactive }
    end

    trait :deleted do
      deleted_at { Time.current }
    end

    trait :with_departments do
      after(:create) do |clinic|
        create_list(:department, 3, clinic: clinic)
      end
    end
  end
end