# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Search::NormalizeQuery do
  describe '.call' do
    context 'when input contains vietnamese accents' do
      it 'normalizes accented vietnamese text to ascii' do
        expect(described_class.call('đau bụng')).to eq('dau bung')
        expect(described_class.call('nôn mửa')).to eq('non mua')
        expect(described_class.call('mụn')).to eq('mun')
        expect(described_class.call('tai mũi họng')).to eq('tai mui hong')
        expect(described_class.call('cơ xương khớp')).to eq('co xuong khop')
      end
    end

    context 'when input contains uppercase letters and extra spaces' do
      it 'normalizes casing and collapses spaces' do
        expect(described_class.call('  ĐAU   BỤNG  ')).to eq('dau bung')
      end
    end

    context 'when input contains punctuation or special characters' do
      it 'removes punctuation and keeps normalized words' do
        expect(described_class.call('đau-bụng!!!')).to eq('dau bung')
      end
    end

    context 'when input is blank' do
      it 'returns empty string' do
        expect(described_class.call(nil)).to eq('')
        expect(described_class.call('')).to eq('')
        expect(described_class.call('   ')).to eq('')
      end
    end
  end
end