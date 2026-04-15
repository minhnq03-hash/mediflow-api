# frozen_string_literal: true

require 'rails_helper'

RSpec.describe LoginHistory, type: :model do
  let(:user) { create(:user) }

  let(:desktop_request) do
    double('request',
      remote_ip:  '127.0.0.1',
      user_agent: 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) Chrome/100'
    )
  end

  let(:mobile_request) do
    double('request',
      remote_ip:  '127.0.0.1',
      user_agent: 'Mozilla/5.0 (iPhone; CPU iPhone OS 15_0) Safari/604'
    )
  end

  let(:android_request) do
    double('request',
      remote_ip:  '127.0.0.1',
      user_agent: 'Mozilla/5.0 (Linux; Android 11) Firefox/90'
    )
  end

  # ─── Associations ──────────────────────────────
  describe 'associations' do
    it { is_expected.to belong_to(:user) }
  end

  # ─── Scopes ────────────────────────────────────
  describe 'scopes' do
    describe '.recent' do
      it 'sắp xếp sign_in_at mới nhất lên trước' do
        old_h = create(:login_history, :old,  user: user)
        new_h = create(:login_history, user: user, sign_in_at: Time.current)

        expect(described_class.recent.first).to eq(new_h)
        expect(described_class.recent.last).to  eq(old_h)
      end
    end

    describe '.active' do
      it 'chỉ trả về session chưa sign_out' do
        active = create(:login_history, user: user, sign_out_at: nil)
        ended  = create(:login_history, :signed_out, user: user)

        expect(described_class.active).to     include(active)
        expect(described_class.active).not_to include(ended)
      end
    end
  end

  # ─── Class Methods ─────────────────────────────
  describe '.log_sign_in' do
    it 'tạo login history record' do
      expect {
        described_class.log_sign_in(user, desktop_request)
      }.to change(described_class, :count).by(1)
    end

    it 'lưu đúng ip_address' do
      described_class.log_sign_in(user, desktop_request)
      expect(described_class.last.ip_address).to eq('127.0.0.1')
    end

    it 'lưu đúng user' do
      described_class.log_sign_in(user, desktop_request)
      expect(described_class.last.user).to eq(user)
    end

    it 'set sign_in_at' do
      described_class.log_sign_in(user, desktop_request)
      expect(described_class.last.sign_in_at).to be_present
    end

    context 'phát hiện desktop' do
      before { described_class.log_sign_in(user, desktop_request) }

      it { expect(described_class.last.device_type).to eq('desktop') }
      it { expect(described_class.last.browser).to     eq('Chrome') }
      it { expect(described_class.last.os).to          eq('macOS') }
    end

    context 'phát hiện iPhone/iOS' do
      before { described_class.log_sign_in(user, mobile_request) }

      it { expect(described_class.last.device_type).to eq('mobile') }
      it { expect(described_class.last.browser).to     eq('Safari') }
      it { expect(described_class.last.os).to          eq('iOS') }
    end

    context 'phát hiện Android' do
      before { described_class.log_sign_in(user, android_request) }

      it { expect(described_class.last.device_type).to eq('mobile') }
      it { expect(described_class.last.os).to          eq('Android') }
    end

    context 'khi có lỗi xảy ra' do
      before { allow(described_class).to receive(:create!).and_raise(StandardError) }

      it 'không raise error' do
        expect { described_class.log_sign_in(user, desktop_request) }.not_to raise_error
      end
    end
  end

  describe '.log_sign_out' do
    it 'set sign_out_at cho session active gần nhất' do
      history = create(:login_history, user: user, sign_out_at: nil)
      described_class.log_sign_out(user)
      expect(history.reload.sign_out_at).to be_present
    end

    it 'chỉ update session gần nhất' do
      old_h = create(:login_history, :old,  user: user, sign_out_at: nil)
      new_h = create(:login_history, user: user, sign_out_at: nil, sign_in_at: Time.current)

      described_class.log_sign_out(user)

      expect(new_h.reload.sign_out_at).to be_present
      expect(old_h.reload.sign_out_at).to be_nil
    end

    it 'không raise error khi không có active session' do
      expect { described_class.log_sign_out(user) }.not_to raise_error
    end
  end
end