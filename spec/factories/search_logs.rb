# frozen_string_literal: true

FactoryBot.define do
  factory :search_log do
    query { 'đau bụng' }
    normalized_query { 'dau bung' }
    suggested_specialty { 'Gastroenterology' }
    matched_keywords { ['dau bung'] }
    result_count { 1 }
    user { nil }
    clinic { nil }
  end
end