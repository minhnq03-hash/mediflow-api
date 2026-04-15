# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Users::AssignRoleService do
  let(:admin) { create(:user, :admin) }
  let(:user)  { create(:user) }

  describe '.call' do
    context 'với valid role' do
      subject(:result) do
        described_class.call(user: user, role: 'doctor', current_user: admin)
      end

      it { expect(result.success?).to be true }
      it { expect(result.data).to eq(user) }

      it 'assign role cho user' do
        result
        expect(user.reload.has_role?(:doctor)).to be true
      end
    end

    context 'với invalid role' do
      subject(:result) do
        described_class.call(user: user, role: 'hacker', current_user: admin)
      end

      it { expect(result.success?).to be false }
      it { expect(result.errors).to include('Invalid role: hacker') }

      it 'không assign role' do
        result
        expect(user.reload.has_role?(:hacker)).to be false
      end
    end

    context 'khi user đã có role' do
      before { user.add_role(:doctor) }

      it 'failure với message đúng' do
        result = described_class.call(
          user: user, role: 'doctor', current_user: admin)
        expect(result.success?).to be false
        expect(result.errors).to include('User already has role: doctor')
      end
    end

    context 'với tất cả valid roles' do
      User::VALID_ROLES.reject { |r| r == 'patient' }.each do |role|
        it "assign role '#{role}' thành công" do
          target = create(:user)
          result = described_class.call(
            user: target, role: role, current_user: admin)
          expect(result.success?).to be true
        end
      end

      it "assign role 'patient' fail vì user mới đã có role patient tự động" do
        target = create(:user)
        result = described_class.call(
          user: target, role: 'patient', current_user: admin)
        expect(result.success?).to be false
        expect(result.errors).to include('User already has role: patient')
      end
    end
  end
end