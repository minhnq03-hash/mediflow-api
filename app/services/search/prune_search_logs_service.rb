# frozen_string_literal: true

module Search
  class PruneSearchLogsService < ApplicationService
    DEFAULT_RETENTION_DAYS = ENV.fetch('SEARCH_LOG_RETENTION_DAYS', 90).to_i
    BATCH_SIZE = ENV.fetch('SEARCH_LOG_PRUNE_BATCH_SIZE', 10_000).to_i

    def initialize(retention_days: DEFAULT_RETENTION_DAYS)
      @retention_days = retention_days.to_i
    end

    def call
      cutoff_time = @retention_days.days.ago
      deleted_count = 0

      SearchLog.where('created_at < ?', cutoff_time).in_batches(of: BATCH_SIZE) do |relation|
        deleted_count += relation.delete_all
      end

      Rails.logger.info("[SearchLog] Pruned #{deleted_count} records older than #{@retention_days} days")
      deleted_count
    rescue StandardError => e
      Rails.logger.error("[SearchLog] Failed to prune logs: #{e.message}")
      0
    end
  end
end