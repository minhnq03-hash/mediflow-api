# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Clinic, type: :model do
  subject(:clinic) { build(:clinic) }

  # ─── Associations ────────────────────────────────────────────────
  describe 'associations' do
    it { is_expected.to have_many(:users).dependent(:nullify) }
    it { is_expected.to have_many(:departments).dependent(:destroy) }
    it { is_expected.to have_many(:doctor_profiles).dependent(:destroy) }
    it { is_expected.to have_many(:audit_logs).dependent(:destroy) }
    it { is_expected.to have_many(:rooms).dependent(:destroy) }
    it { is_expected.to have_many(:clinic_working_hours).dependent(:destroy) }
    it { is_expected.to have_many(:clinic_holidays).dependent(:destroy) }
    it { is_expected.to have_many(:service_catalogs).dependent(:destroy) }
  end

  # ─── Validations ─────────────────────────────────────────────────
  describe 'validations' do
    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_presence_of(:status) }
    it { is_expected.to validate_uniqueness_of(:slug) }

    it 'validates name length minimum 2' do
      clinic.name = 'A'
      expect(clinic).not_to be_valid
      expect(clinic.errors[:name]).to be_present
    end

    it 'validates name length maximum 100' do
      clinic.name = 'A' * 101
      expect(clinic).not_to be_valid
    end

    it 'validates email format when present' do
      clinic.email = 'invalid-email'
      expect(clinic).not_to be_valid
      expect(clinic.errors[:email]).to be_present
    end

    it 'allows blank email' do
      clinic.email = ''
      expect(clinic).to be_valid
    end

    it 'validates slug format - chỉ cho phép lowercase, số, gạch ngang' do
      clinic.slug = 'Invalid Slug!'
      expect(clinic).not_to be_valid
      expect(clinic.errors[:slug]).to be_present
    end
  end

  # ─── Enums ───────────────────────────────────────────────────────
  describe 'enums' do
    it 'defines status enum' do
      expect(described_class.statuses.keys).to match_array(%w[active inactive suspended])
    end
  end

  # ─── Scopes ──────────────────────────────────────────────────────
  describe 'scopes' do
    describe '.not_deleted' do
      it 'chỉ trả về clinic chưa xóa' do
        active  = create(:clinic, deleted_at: nil)
        deleted = create(:clinic, deleted_at: Time.current)

        expect(described_class.not_deleted).to     include(active)
        expect(described_class.not_deleted).not_to include(deleted)
      end
    end

    describe '.ordered' do
      it 'sắp xếp theo created_at desc' do
        old_clinic = create(:clinic, created_at: 2.days.ago)
        new_clinic = create(:clinic, created_at: 1.day.ago)

        expect(described_class.ordered.first).to eq(new_clinic)
        expect(described_class.ordered.last).to  eq(old_clinic)
      end
    end
  end

  # ─── Callbacks ───────────────────────────────────────────────────
  describe '#generate_slug' do
    it 'tự generate slug từ name' do
      clinic = create(:clinic, name: 'My Test Clinic')
      expect(clinic.slug).to be_present
      expect(clinic.slug).to match(/\A[a-z0-9-]+\z/)
    end

    it 'không override slug nếu đã có' do
      clinic = create(:clinic, slug: 'my-custom-slug')
      expect(clinic.slug).to eq('my-custom-slug')
    end

    it 'tạo slug unique khi bị trùng' do
      create(:clinic, name: 'Same Name', slug: 'same-name')
      clinic2 = create(:clinic, name: 'Same Name')
      expect(clinic2.slug).not_to eq('same-name')
      expect(clinic2.slug).to start_with('same-name')
    end

    it 'convert tiếng Việt sang ASCII trong slug' do
      clinic = create(:clinic, name: 'Phòng Khám Đa Khoa')
      expect(clinic.slug).to match(/\A[a-z0-9-]+\z/)
      expect(clinic.slug).not_to match(/[àáạảãđ]/)
    end
  end

  # ─── Instance Methods ────────────────────────────────────────────
  describe '#full_address' do
    it 'kết hợp address và city' do
      clinic.address = '123 Main St'
      clinic.city    = 'HCM'
      expect(clinic.full_address).to eq('123 Main St, HCM')
    end

    it 'bỏ qua nil values' do
      clinic.address = nil
      clinic.city    = 'HCM'
      expect(clinic.full_address).to eq('HCM')
    end
  end

  describe '#doctors_count' do
    it 'đếm số active doctor profiles' do
      clinic = create(:clinic)
      create(:doctor_profile, clinic:, status: :active)
      create(:doctor_profile, clinic:, status: :active)
      create(:doctor_profile, clinic:, status: :inactive)

      expect(clinic.doctors_count).to eq(2)
    end
  end
end