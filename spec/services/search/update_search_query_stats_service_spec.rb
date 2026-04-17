# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Search::UpdateSearchQueryStatsService do
  describe '.call' do
    context 'when no matching daily stat exists yet' do
      it 'creates a new stat record' do
        search_log = create(
          :search_log,
          normalized_query: 'dau bung',
          suggested_specialty: 'Gastroenterology',
          result_count: 1
        )

        expect do
          described_class.call(search_log: search_log)
        end.to change(SearchQueryStat, :count).by(1)

        stat = SearchQueryStat.last
        expect(stat.search_count).to eq(1)
        expect(stat.zero_result_count).to eq(0)
      end
    end

    context 'when matching daily stat already exists' do
      it 'increments counts on the existing record' do
        stat = create(
          :search_query_stat,
          stat_date: Date.current,
          normalized_query: 'dau bung',
          suggested_specialty: 'Gastroenterology',
          search_count: 2,
          zero_result_count: 1
        )

        search_log = create(
          :search_log,
          normalized_query: 'dau bung',
          suggested_specialty: 'Gastroenterology',
          result_count: 0
        )

        described_class.call(search_log: search_log)

        stat.reload
        expect(stat.search_count).to eq(3)
        expect(stat.zero_result_count).to eq(2)
      end
    end

    context 'when normalized query is blank' do
      it 'does not create any stat record' do
        search_log = create(:search_log, normalized_query: '')

        expect do
          described_class.call(search_log: search_log)
        end.not_to change(SearchQueryStat, :count)
      end
    end
  end
end