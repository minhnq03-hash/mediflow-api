# frozen_string_literal: true

require 'rails_helper'

RSpec.describe SymptomSynonym, type: :model do
  it 'is valid with valid attributes' do
    expect(build(:symptom_synonym)).to be_valid
  end

  it 'normalizes keyword before validation' do
    record = described_class.new(
      keyword: 'đau bụng',
      specialty: 'Gastroenterology',
      weight: 15,
      active: true
    )

    record.valid?
    expect(record.normalized_keyword).to eq('dau bung')
  end

  it 'requires keyword' do
    record = build(:symptom_synonym, keyword: nil)
    expect(record).not_to be_valid
  end

  it 'requires specialty' do
    record = build(:symptom_synonym, specialty: nil)
    expect(record).not_to be_valid
  end

  it 'requires positive weight' do
    record = build(:symptom_synonym, weight: 0)
    expect(record).not_to be_valid
  end
end