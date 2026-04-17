# frozen_string_literal: true

module Search
  class UpdateSearchQueryStatsService < ApplicationService
    def initialize(search_log:)
      @search_log = search_log
    end

    def call
      return if @search_log.normalized_query.blank?

      stat = SearchQueryStat.find_or_initialize_by(
        stat_date: Date.current,
        normalized_query: @search_log.normalized_query,
        suggested_specialty: @search_log.suggested_specialty
      )

      stat.search_count ||= 0
      stat.zero_result_count ||= 0

      stat.search_count += 1
      stat.zero_result_count += 1 if @search_log.result_count.to_i.zero?

      stat.save!
      stat
    rescue StandardError => e
      Rails.logger.error("[SearchQueryStat] Failed to update stats: #{e.message}")
      nil
    end
  end
end