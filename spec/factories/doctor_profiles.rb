# frozen_string_literal: true

FactoryBot.define do
  factory :doctor_profile do
    association :user, :doctor
    association :clinic
    association :department
    specialization      { 'Internal Medicine' }
    license_number      { "VN-#{Faker::Alphanumeric.unique.alphanumeric(number: 8).upcase}" }
    years_of_experience { rand(1..20) }
    education           { Faker::Lorem.sentence }
    bio                 { Faker::Lorem.paragraph }
    consultation_fee    { rand(100_000..500_000) }
    status              { :active }

    trait :inactive do
      status { :inactive }
    end

    trait :on_leave do
      status { :on_leave }
    end

    trait :without_department do
      department { nil }
    end
  end
end