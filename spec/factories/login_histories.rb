# frozen_string_literal: true

FactoryBot.define do
  factory :login_history do
    association :user
    ip_address   { Faker::Internet.ip_v4_address }
    user_agent   { 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7)' }
    device_type  { 'desktop' }
    browser      { 'Chrome' }
    os           { 'macOS' }
    sign_in_at   { Time.current }
    sign_out_at  { nil }

    trait :mobile do
      device_type { 'mobile' }
      browser     { 'Safari' }
      os          { 'iOS' }
      user_agent  { 'Mozilla/5.0 (iPhone; CPU iPhone OS 15_0)' }
    end

    trait :signed_out do
      sign_out_at { Time.current }
    end

    trait :old do
      sign_in_at  { 7.days.ago }
      sign_out_at { 7.days.ago + 1.hour }
    end
  end
end