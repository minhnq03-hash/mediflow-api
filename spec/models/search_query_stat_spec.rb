# frozen_string_literal: true

require 'rails_helper'

RSpec.describe SearchQueryStat, type: :model do
  it 'is valid with valid attributes' do
    expect(build(:search_query_stat)).to be_valid
  end

  it 'requires stat_date' do
    record = build(:search_query_stat, stat_date: nil)
    expect(record).not_to be_valid
  end

  it 'requires normalized_query' do
    record = build(:search_query_stat, normalized_query: nil)
    expect(record).not_to be_valid
  end

  it 'requires non-negative counters' do
    record = build(:search_query_stat, search_count: -1)
    expect(record).not_to be_valid

    record = build(:search_query_stat, zero_result_count: -1)
    expect(record).not_to be_valid
  end
end