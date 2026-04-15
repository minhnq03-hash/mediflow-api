# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Clinics::UpdateClinicService do
  let(:admin)  { create(:user, :super_admin) }
  let(:clinic) { create(:clinic, name: 'Original Name', city: 'HCM') }

  describe '.call' do
    context 'với valid params' do
      subject(:result) do
        described_class.call(
          clinic: clinic, params: { name: 'Updated Name', city: 'Hanoi' },
          current_user: admin
        )
      end

      it { expect(result.success?).to be true }
      it { expect(result.data.name).to eq('Updated Name') }
      it { expect(result.data.city).to eq('Hanoi') }

      it 'persist vào DB' do
        result
        expect(clinic.reload.name).to eq('Updated Name')
      end
    end

    context 'với invalid params' do
      it 'failure khi name blank' do
        result = described_class.call(
          clinic: clinic, params: { name: '' }, current_user: admin)
        expect(result.success?).to be false
        expect(result.errors).to be_present
      end

      it 'không update DB khi invalid' do
        described_class.call(
          clinic: clinic, params: { name: '' }, current_user: admin)
        expect(clinic.reload.name).to eq('Original Name')
      end
    end
  end
end