# frozen_string_literal: true

require 'rails_helper'

RSpec.describe SearchLog, type: :model do
  it 'is valid with valid attributes' do
    expect(build(:search_log)).to be_valid
  end

  it 'requires non-negative result_count' do
    record = build(:search_log, result_count: -1)
    expect(record).not_to be_valid
  end

  it 'supports zero_results scope' do
    zero_log = create(:search_log, result_count: 0)
    create(:search_log, result_count: 2)

    expect(described_class.zero_results).to include(zero_log)
    expect(described_class.zero_results.count).to eq(1)
  end
end