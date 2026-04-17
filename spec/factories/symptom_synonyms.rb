# frozen_string_literal: true

FactoryBot.define do
  factory :symptom_synonym do
    keyword { 'đau bụng' }
    normalized_keyword { 'dau bung' }
    specialty { 'Gastroenterology' }
    weight { 15 }
    active { true }
  end
end