# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Clinics::CreateClinicService do
  let(:admin) { create(:user, :super_admin) }
  let(:valid_params) do
    {
      name:    'Test Clinic',
      phone:   '0901234567',
      email:   'test@clinic.com',
      address: '123 Street',
      city:    'HCM'
    }
  end

  describe '.call' do
    context 'với valid params' do
      subject(:result) do
        described_class.call(params: valid_params, current_user: admin)
      end

      it { expect(result.success?).to be true }
      it { expect { result }.to change(Clinic, :count).by(1) }
      it { expect(result.data).to be_a(Clinic) }
      it { expect(result.data.name).to eq('Test Clinic') }
      it { expect(result.data.slug).to match(/\A[a-z0-9-]+\z/) }
      it { expect(result.data.status).to eq('active') }
    end

    context 'với invalid params' do
      it 'failure khi thiếu name' do
        result = described_class.call(
          params: valid_params.merge(name: ''), current_user: admin)
        expect(result.success?).to be false
        expect(result.errors).to include("Name can't be blank")
      end

      it 'không tạo DB khi invalid' do
        expect {
          described_class.call(
            params: valid_params.merge(name: ''), current_user: admin)
        }.not_to change(Clinic, :count)
      end

      it 'failure khi name quá ngắn' do
        result = described_class.call(
          params: valid_params.merge(name: 'A'), current_user: admin)
        expect(result.success?).to be false
      end
    end

    context 'khi slug conflict' do
      before { create(:clinic, name: 'Test Clinic') }

      it 'tạo unique slug' do
        result = described_class.call(params: valid_params, current_user: admin)
        expect(result.success?).to be true
        expect(result.data.slug).not_to eq('test-clinic')
      end
    end
  end
end