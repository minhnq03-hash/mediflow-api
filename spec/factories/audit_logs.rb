# frozen_string_literal: true

FactoryBot.define do
  factory :audit_log do
    association :user
    association :clinic
    action        { 'create' }
    resource_type { 'Clinic' }
    resource_id   { 1 }
    changes_data  { { 'name' => ['Old Name', 'New Name'] } }
    ip_address    { Faker::Internet.ip_v4_address }
    user_agent    { 'Mozilla/5.0' }

    trait :update_action do
      action { 'update' }
    end

    trait :destroy_action do
      action { 'destroy' }
    end
  end
end