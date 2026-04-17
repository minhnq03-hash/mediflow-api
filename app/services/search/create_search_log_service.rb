# frozen_string_literal: true

module Search
  class CreateSearchLogService < ApplicationService
    def initialize(query:, normalized_query:, suggested_specialty:, matched_keywords:, result_count:, user: nil, clinic: nil)
      @query               = query.to_s
      @normalized_query    = normalized_query.to_s
      @suggested_specialty = suggested_specialty.presence
      @matched_keywords    = Array(matched_keywords).compact
      @result_count        = result_count.to_i
      @user                = user
      @clinic              = clinic
    end

    def call
      search_log = SearchLog.create!(
        query: @query,
        normalized_query: @normalized_query,
        suggested_specialty: @suggested_specialty,
        matched_keywords: @matched_keywords,
        result_count: @result_count,
        user: @user,
        clinic: @clinic
      )

      Search::UpdateSearchQueryStatsService.call(search_log: search_log)

      search_log
    rescue StandardError => e
      Rails.logger.error("[SearchLog] Failed to create search log: #{e.message}")
      nil
    end
  end
end