# frozen_string_literal: true

require 'rails_helper'

RSpec.describe BaseSerializer do
  let(:clinic) { create(:clinic) }

  describe 'default fields' do
    subject(:result) { described_class.render_as_hash(clinic) }

    it 'bao gồm id' do
      expect(result[:id]).to eq(clinic.id)
    end

    it 'bao gồm created_at dạng iso8601' do
      expect(result[:created_at]).to eq(clinic.created_at.iso8601)
    end

    it 'bao gồm updated_at dạng iso8601' do
      expect(result[:updated_at]).to eq(clinic.updated_at.iso8601)
    end

    it 'created_at nil khi object mới chưa lưu' do
      unsaved = build(:clinic)
      result  = described_class.render_as_hash(unsaved)
      expect(result[:created_at]).to be_nil
    end
  end
end