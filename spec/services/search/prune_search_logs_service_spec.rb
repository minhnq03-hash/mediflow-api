# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Search::PruneSearchLogsService do
  describe '.call' do
    context 'when old logs exist beyond retention period' do
      it 'deletes only old logs' do
        old_log = create(:search_log, created_at: 100.days.ago)
        recent_log = create(:search_log, created_at: 10.days.ago)

        deleted_count = described_class.call(retention_days: 90)

        expect(deleted_count).to eq(1)
        expect(SearchLog.exists?(old_log.id)).to be(false)
        expect(SearchLog.exists?(recent_log.id)).to be(true)
      end
    end

    context 'when multiple old logs exist' do
      it 'deletes them in batches and keeps recent logs' do
        create_list(:search_log, 3, created_at: 120.days.ago)
        create_list(:search_log, 2, created_at: 5.days.ago)

        deleted_count = described_class.call(retention_days: 90)

        expect(deleted_count).to eq(3)
        expect(SearchLog.count).to eq(2)
      end
    end
  end
end