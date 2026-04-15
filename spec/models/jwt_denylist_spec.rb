# frozen_string_literal: true

require 'rails_helper'

RSpec.describe JwtDenylist, type: :model do
  # ─── Strategy ──────────────────────────────────
  describe 'Devise JWT Denylist strategy' do
    it 'include Denylist revocation strategy' do
      expect(described_class).to include(
        Devise::JWT::RevocationStrategies::Denylist
      )
    end

    it 'dùng bảng jwt_denylists' do
      expect(described_class.table_name).to eq('jwt_denylists')
    end
  end

  # ─── CRUD ──────────────────────────────────────
  describe 'tạo denylist entry' do
    it 'tạo thành công với jti và exp hợp lệ' do
      entry = described_class.create!(
        jti: SecureRandom.uuid,
        exp: 24.hours.from_now
      )
      expect(entry).to be_persisted
    end

    it 'enforce unique jti' do
      jti = SecureRandom.uuid
      described_class.create!(jti: jti, exp: 24.hours.from_now)

      expect {
        described_class.create!(jti: jti, exp: 24.hours.from_now)
      }.to raise_error(ActiveRecord::RecordNotUnique)
    end
  end
end