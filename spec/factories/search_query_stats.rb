# frozen_string_literal: true

FactoryBot.define do
  factory :search_query_stat do
    stat_date { Date.current }
    normalized_query { 'dau bung' }
    suggested_specialty { 'Gastroenterology' }
    search_count { 3 }
    zero_result_count { 0 }
  end
end