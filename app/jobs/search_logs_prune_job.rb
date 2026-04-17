# frozen_string_literal: true

class SearchLogsPruneJob < ApplicationJob
  queue_as :default

  def perform(retention_days = Search::PruneSearchLogsService::DEFAULT_RETENTION_DAYS)
    Search::PruneSearchLogsService.call(retention_days: retention_days)
  end
end