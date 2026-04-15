# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Users::UpdateUserService do
  let(:admin) { create(:user, :admin) }
  let(:user)  { create(:user, first_name: 'Old', last_name: 'Name') }

  describe '.call' do
    context 'với valid params' do
      subject(:result) do
        described_class.call(
          user: user, params: { first_name: 'New' }, current_user: admin)
      end

      it { expect(result.success?).to be true }
      it { expect(result.data.first_name).to eq('New') }

      it 'persist vào DB' do
        result
        expect(user.reload.first_name).to eq('New')
      end
    end

    context 'với invalid params' do
      it 'failure khi first_name blank' do
        result = described_class.call(
          user: user, params: { first_name: '' }, current_user: admin)
        expect(result.success?).to be false
        expect(result.errors).to be_present
      end

      it 'không update DB khi invalid' do
        described_class.call(
          user: user, params: { first_name: '' }, current_user: admin)
        expect(user.reload.first_name).to eq('Old')
      end
    end
  end
end