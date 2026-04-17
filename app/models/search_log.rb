# frozen_string_literal: true

class SearchLog < ApplicationRecord
  belongs_to :user, optional: true
  belongs_to :clinic, optional: true

  validates :result_count, numericality: { greater_than_or_equal_to: 0 }

  scope :recent, -> { order(created_at: :desc) }
  scope :zero_results, -> { where(result_count: 0) }
  scope :by_specialty, ->(specialty) { where(suggested_specialty: specialty) }
end