# frozen_string_literal: true

FactoryBot.define do
  factory :user do
    first_name            { Faker::Name.first_name }
    last_name             { Faker::Name.last_name }
    email                 { Faker::Internet.unique.email }
    password              { 'password123' }
    password_confirmation { 'password123' }
    phone                 { "09#{Faker::Number.number(digits: 8)}" }
    status                { :active }
    gender                { :male }

    trait :super_admin do
      after(:create) { |user| user.add_role(:super_admin) }
    end

    trait :admin do
      after(:create) { |user| user.add_role(:admin) }
      association :clinic
    end

    trait :doctor do
      after(:create) { |user| user.add_role(:doctor) }
      association :clinic
    end

    trait :nurse do
      after(:create) { |user| user.add_role(:nurse) }
      association :clinic
    end

    # ✅ Thêm trait còn thiếu
    trait :receptionist do
      after(:create) { |user| user.add_role(:receptionist) }
      association :clinic
    end

    trait :patient do
      after(:create) { |user| user.add_role(:patient) }
    end
  end
end