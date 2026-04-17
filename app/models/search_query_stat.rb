# frozen_string_literal: true

class SearchQueryStat < ApplicationRecord
  validates :stat_date, presence: true
  validates :normalized_query, presence: true
  validates :search_count, numericality: { greater_than_or_equal_to: 0 }
  validates :zero_result_count, numericality: { greater_than_or_equal_to: 0 }

  scope :recent, -> { order(stat_date: :desc, search_count: :desc) }
  scope :for_date, ->(date) { where(stat_date: date) }
  scope :top_queries, -> { order(search_count: :desc) }
  scope :zero_result_heavy, -> { order(zero_result_count: :desc) }
end