# frozen_string_literal: true

FactoryBot.define do
  factory :clinic_working_hour do
    association :clinic
    day_of_week { :monday }
    open_time   { '08:00' }
    close_time  { '17:00' }
    is_closed   { false }

    trait :sunday do
      day_of_week { :sunday }
      is_closed   { true }
    end

    trait :saturday do
      day_of_week { :saturday }
      open_time   { '08:00' }
      close_time  { '12:00' }
    end

    trait :closed do
      is_closed { true }
    end
  end
end