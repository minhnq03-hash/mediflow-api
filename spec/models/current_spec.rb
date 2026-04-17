# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Current, type: :model do
  after { described_class.reset }

  # ─── Kế thừa ────────────────────────────────────────────────────────
  describe 'class structure' do
    it 'kế thừa ActiveSupport::CurrentAttributes' do
      expect(described_class.superclass).to eq(ActiveSupport::CurrentAttributes)
    end
  end

  # ─── Attributes ─────────────────────────────────────────────────────
  describe 'attributes' do
    it { expect(described_class).to respond_to(:user) }
    it { expect(described_class).to respond_to(:clinic) }
    it { expect(described_class).to respond_to(:request_id) }
    it { expect(described_class).to respond_to(:user_agent) }
    it { expect(described_class).to respond_to(:ip_address) }
  end

  # ─── Thread-local behavior ──────────────────────────────────────────
  describe 'thread-local storage' do
    let(:user)   { build_stubbed(:user) }
    let(:clinic) { build_stubbed(:clinic) }

    it 'lưu và đọc user' do
      described_class.user = user
      expect(described_class.user).to eq(user)
    end

    it 'lưu và đọc clinic' do
      described_class.clinic = clinic
      expect(described_class.clinic).to eq(clinic)
    end

    it 'lưu và đọc request_id' do
      described_class.request_id = 'req-123'
      expect(described_class.request_id).to eq('req-123')
    end

    it 'lưu và đọc user_agent' do
      described_class.user_agent = 'Mozilla/5.0'
      expect(described_class.user_agent).to eq('Mozilla/5.0')
    end

    it 'lưu và đọc ip_address' do
      described_class.ip_address = '192.168.1.1'
      expect(described_class.ip_address).to eq('192.168.1.1')
    end
  end

  # ─── Reset ──────────────────────────────────────────────────────────
  describe '.reset' do
    it 'clear tất cả attributes về nil' do
      described_class.user       = build_stubbed(:user)
      described_class.request_id = 'req-abc'

      described_class.reset

      expect(described_class.user).to       be_nil
      expect(described_class.request_id).to be_nil
    end
  end
end