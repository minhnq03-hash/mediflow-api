# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Search::CreateSearchLogService do
  let(:clinic) { create(:clinic) }
  let(:user) { create(:user, :patient, clinic: clinic) }

  describe '.call' do
    context 'when valid attributes are provided' do
      it 'creates a search log record' do
        expect do
          described_class.call(
            query: 'đau bụng',
            normalized_query: 'dau bung',
            suggested_specialty: 'Gastroenterology',
            matched_keywords: ['dau bung'],
            result_count: 2,
            user: user,
            clinic: clinic
          )
        end.to change(SearchLog, :count).by(1)
      end

      it 'creates or updates daily query stats' do
        expect do
          described_class.call(
            query: 'đau bụng',
            normalized_query: 'dau bung',
            suggested_specialty: 'Gastroenterology',
            matched_keywords: ['dau bung'],
            result_count: 0,
            user: user,
            clinic: clinic
          )
        end.to change(SearchQueryStat, :count).by(1)

        stat = SearchQueryStat.last
        expect(stat.normalized_query).to eq('dau bung')
        expect(stat.suggested_specialty).to eq('Gastroenterology')
        expect(stat.search_count).to eq(1)
        expect(stat.zero_result_count).to eq(1)
      end
    end

    context 'when user and clinic are nil' do
      it 'still creates the search log' do
        expect do
          described_class.call(
            query: 'mụn',
            normalized_query: 'mun',
            suggested_specialty: 'Dermatology',
            matched_keywords: ['mun'],
            result_count: 1,
            user: nil,
            clinic: nil
          )
        end.to change(SearchLog, :count).by(1)

        log = SearchLog.last
        expect(log.user).to be_nil
        expect(log.clinic).to be_nil
      end
    end
  end
end