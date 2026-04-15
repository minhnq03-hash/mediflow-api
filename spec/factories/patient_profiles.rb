# frozen_string_literal: true

FactoryBot.define do
  factory :patient_profile do
    association :user, :patient
    blood_type               { %w[A+ A- B+ B- AB+ AB- O+ O-].sample }
    allergies                { 'Penicillin' }
    chronic_diseases         { 'None' }
    emergency_contact_name   { Faker::Name.name }
    emergency_contact_phone  { "09#{Faker::Number.number(digits: 8)}" }
    insurance_number         { Faker::Alphanumeric.alphanumeric(number: 10).upcase }
    insurance_provider       { 'BHYT' }
    notes                    { Faker::Lorem.sentence }
  end
end