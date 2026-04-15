# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Department, type: :model do
  let(:clinic) { create(:clinic) }
  subject(:department) { build(:department, clinic: clinic) }

  # ─── Associations ──────────────────────────────
  describe 'associations' do
    it { is_expected.to belong_to(:clinic) }
    it { is_expected.to have_many(:doctor_profiles).dependent(:nullify) }
  end

  # ─── Validations ───────────────────────────────
  describe 'validations' do
    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_length_of(:name).is_at_least(2).is_at_most(100) }

    describe 'code uniqueness' do
      before { create(:department, clinic: clinic, code: 'IM') }

      it 'không cho phép trùng code trong cùng clinic' do
        dup = build(:department, clinic: clinic, code: 'IM')
        expect(dup).not_to be_valid
        expect(dup.errors[:code]).to be_present
      end

      it 'cho phép cùng code ở clinic khác' do
        other_clinic = create(:clinic)
        dept = build(:department, clinic: other_clinic, code: 'IM')
        expect(dept).to be_valid
      end

      it 'cho phép code blank' do
        dept = build(:department, clinic: clinic, code: '')
        expect(dept).to be_valid
      end
    end
  end

  # ─── Enums ─────────────────────────────────────
  describe 'enums' do
    it { is_expected.to define_enum_for(:status).with_values(active: 0, inactive: 1).with_prefix(:status) }
  end

  # ─── Scopes ────────────────────────────────────
  describe 'scopes' do
    describe '.not_deleted' do
      it 'chỉ trả về department chưa xóa' do
        active  = create(:department, clinic: clinic, deleted_at: nil)
        deleted = create(:department, :deleted, clinic: clinic)

        expect(described_class.not_deleted).to     include(active)
        expect(described_class.not_deleted).not_to include(deleted)
      end
    end

    describe '.ordered' do
      it 'sắp xếp theo tên alphabetically' do
        create(:department, clinic: clinic, name: 'Zzz Department', code: 'ZZZ')
        create(:department, clinic: clinic, name: 'Aaa Department', code: 'AAA')

        result = described_class.ordered
        expect(result.first.name).to start_with('A')
        expect(result.last.name).to  start_with('Z')
      end
    end

    describe '.active' do
      it 'chỉ trả về department active' do
        active   = create(:department, clinic: clinic, status: :active)
        inactive = create(:department, :inactive, clinic: clinic)

        expect(described_class.active).to     include(active)
        expect(described_class.active).not_to include(inactive)
      end
    end
  end

  # ─── Instance Methods ──────────────────────────
  describe '#soft_delete!' do
    it 'set deleted_at timestamp' do
      dept = create(:department, clinic: clinic)
      expect { dept.soft_delete! }.to change { dept.deleted_at }.from(nil)
    end
  end

  describe '#restore!' do
    it 'xóa deleted_at timestamp' do
      dept = create(:department, :deleted, clinic: clinic)
      dept.restore!
      expect(dept.deleted_at).to be_nil
    end
  end

  describe '#deleted?' do
    it 'trả về true khi đã xóa' do
      dept = create(:department, :deleted, clinic: clinic)
      expect(dept.deleted?).to be true
    end

    it 'trả về false khi chưa xóa' do
      dept = create(:department, clinic: clinic)
      expect(dept.deleted?).to be false
    end
  end
end