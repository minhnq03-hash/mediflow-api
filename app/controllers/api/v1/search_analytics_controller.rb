# frozen_string_literal: true

module Api
  module V1
    class SearchAnalyticsController < BaseController
      def index
        authorize :search_analytics, :index?

        start_date = parse_date(params[:start_date]) || 30.days.ago.to_date
        end_date   = parse_date(params[:end_date]) || Date.current
        limit      = params[:limit].presence&.to_i || 10

        scope = SearchQueryStat.where(stat_date: start_date..end_date)

        top_queries = scope
                      .group(:normalized_query)
                      .sum(:search_count)
                      .sort_by { |_query, count| -count }
                      .first(limit)
                      .map do |query, count|
          {
            normalized_query: query,
            search_count: count
          }
        end

        zero_result_queries = scope
                              .group(:normalized_query)
                              .sum(:zero_result_count)
                              .sort_by { |_query, count| -count }
                              .first(limit)
                              .map do |query, count|
          {
            normalized_query: query,
            zero_result_count: count
          }
        end

        top_specialties = scope
                          .where.not(suggested_specialty: [nil, ''])
                          .group(:suggested_specialty)
                          .sum(:search_count)
                          .sort_by { |_specialty, count| -count }
                          .first(limit)
                          .map do |specialty, count|
          {
            suggested_specialty: specialty,
            search_count: count
          }
        end

        summary = {
          total_searches: scope.sum(:search_count),
          total_zero_results: scope.sum(:zero_result_count),
          total_distinct_queries: scope.select(:normalized_query).distinct.count,
          date_range: {
            start_date: start_date,
            end_date: end_date
          }
        }

        render_success(
          data: {
            top_queries: top_queries,
            zero_result_queries: zero_result_queries,
            top_specialties: top_specialties,
            summary: summary
          }
        )
      end

      private

      def parse_date(value)
        return nil if value.blank?

        Date.parse(value)
      rescue ArgumentError
        nil
      end
    end
  end
end