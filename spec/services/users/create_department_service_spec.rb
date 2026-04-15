# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Departments::CreateDepartmentService do
  let(:admin)  { create(:user, :admin) }
  let(:clinic) { create(:clinic) }
  let(:valid_params) { { name: 'Cardiology', code: 'CARD', status: :active } }

  describe '.call' do
    context 'với valid params' do
      subject(:result) do
        described_class.call(
          clinic: clinic, params: valid_params, current_user: admin)
      end

      it { expect(result.success?).to be true }
      it { expect { result }.to change(Department, :count).by(1) }
      it { expect(result.data.clinic).to eq(clinic) }
      it { expect(result.data.name).to eq('Cardiology') }
      it { expect(result.data.code).to eq('CARD') }
    end

    context 'với invalid params' do
      it 'failure khi thiếu name' do
        result = described_class.call(
          clinic: clinic,
          params: valid_params.merge(name: ''),
          current_user: admin
        )
        expect(result.success?).to be false
        expect(result.errors).to be_present
      end

      it 'không tạo DB khi invalid' do
        expect {
          described_class.call(
            clinic: clinic,
            params: valid_params.merge(name: ''),
            current_user: admin
          )
        }.not_to change(Department, :count)
      end

      it 'failure khi code trùng trong cùng clinic' do
        create(:department, clinic: clinic, code: 'CARD')
        result = described_class.call(
          clinic: clinic, params: valid_params, current_user: admin)
        expect(result.success?).to be false
      end
    end
  end
end