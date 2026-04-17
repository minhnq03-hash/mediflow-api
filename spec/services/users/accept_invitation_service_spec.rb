# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Users::AcceptInvitationService do
  let(:token) { SecureRandom.urlsafe_base64(32) }
  let!(:invited_user) do
    create(:user,
      invitation_token:       token,
      invitation_sent_at:     Time.current,
      invitation_accepted_at: nil,
      status:                 :pending
    )
  end

  subject(:result) do
    described_class.call(
      token:                 token,
      password:              'NewPass@123',
      password_confirmation: 'NewPass@123'
    )
  end

  # ─── Success ─────────────────────────────────────────────────────
  context 'khi token hợp lệ và password đúng' do
    it 'trả về success' do
      expect(result.success?).to be true
    end

    it 'clear invitation_token' do
      result
      expect(invited_user.reload.invitation_token).to be_nil
    end

    it 'set invitation_accepted_at' do
      result
      expect(invited_user.reload.invitation_accepted_at).to be_present
    end

    it 'set status active' do
      result
      expect(invited_user.reload.status).to eq('active')
    end

    it 'trả về user trong data' do
      expect(result.data).to eq(invited_user.reload)
    end
  end

  # ─── Invalid token ────────────────────────────────────────────────
  context 'khi token không tồn tại' do
    subject(:result) do
      described_class.call(
        token:                 'invalid_token',
        password:              'NewPass@123',
        password_confirmation: 'NewPass@123'
      )
    end

    it 'trả về failure' do
      expect(result.failure?).to be true
    end

    it 'trả về error message' do
      expect(result.errors).to include('Invalid or expired invitation')
    end
  end

  # ─── Expired token ────────────────────────────────────────────────
  context 'khi invitation đã hết hạn (> 48h)' do
    before { invited_user.update!(invitation_sent_at: 49.hours.ago) }

    it 'trả về failure' do
      expect(result.failure?).to be true
    end

    it 'trả về error message' do
      expect(result.errors).to include('Invalid or expired invitation')
    end
  end

  # ─── Already accepted ─────────────────────────────────────────────
  context 'khi invitation đã được accept' do
    before { invited_user.update!(invitation_accepted_at: Time.current, invitation_token: nil) }

    it 'trả về failure' do
      expect(result.failure?).to be true
    end
  end

  # ─── Password mismatch ────────────────────────────────────────────
  context 'khi password không khớp' do
    subject(:result) do
      described_class.call(
        token:                 token,
        password:              'NewPass@123',
        password_confirmation: 'WrongPass@123'
      )
    end

    it 'trả về failure' do
      expect(result.failure?).to be true
    end

    it 'trả về error message' do
      expect(result.errors).to include('Passwords do not match')
    end
  end
end