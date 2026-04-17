# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Users::InviteStaffService do
  let(:clinic) { create(:clinic) }
  # ✅ FIX: build_stubbed thay vì create → admin không tạo vào DB
  # Lý do: service chỉ cần admin.id và admin.email, không cần persist
  let(:admin)  { build_stubbed(:user) }

  let(:valid_params) do
    {
      email:      'doctor@test.com',
      first_name: 'John',
      last_name:  'Doe',
      role:       'doctor'
    }
  end

  subject(:result) { described_class.call(clinic:, params: valid_params, invited_by: admin) }

  before { allow(UserMailer).to receive_message_chain(:invitation_email, :deliver_later) }

  context 'khi params hợp lệ' do
    it 'trả về success' do
      expect(result.success?).to be true
    end

    it 'tạo user mới' do
      # ✅ admin là build_stubbed → không tính vào DB count
      expect { result }.to change(User, :count).by(1)
    end

    it 'set invitation_token' do
      expect(result.data.invitation_token).to be_present
    end

    it 'set invitation_sent_at' do
      expect(result.data.invitation_sent_at).to be_present
    end

    it 'set invited_by_id' do
      expect(result.data.invited_by_id).to eq(admin.id)
    end

    it 'set clinic_id' do
      expect(result.data.clinic_id).to eq(clinic.id)
    end

    it 'assign đúng role' do
      expect(result.data.has_role?(:doctor)).to be true
    end

    it 'gửi invitation email' do
      expect(UserMailer).to receive_message_chain(:invitation_email, :deliver_later)
      result
    end

    it 'status là pending' do
      expect(result.data.status).to eq('pending')
    end
  end

  context 'khi role không hợp lệ' do
    let(:valid_params) do
      { email: 'x@test.com', first_name: 'X', last_name: 'Y', role: 'super_admin' }
    end

    it 'trả về failure' do
      expect(result.failure?).to be true
    end

    it 'không tạo user' do
      expect { result }.not_to change(User, :count)
    end

    it 'trả về error message' do
      expect(result.errors).to include('Invalid role')
    end
  end

  context 'khi email đã tồn tại' do
    before { create(:user, email: 'doctor@test.com') }

    it 'trả về failure' do
      expect(result.failure?).to be true
    end

    it 'không tạo user mới' do
      # ✅ before đã tạo 1 user, result không tạo thêm → count không đổi
      expect { result }.not_to change(User, :count)
    end
  end
end