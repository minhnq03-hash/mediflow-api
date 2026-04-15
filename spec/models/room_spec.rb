# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Room, type: :model do
  let(:clinic)     { create(:clinic) }
  let(:department) { create(:department, clinic: clinic) }

  subject(:room) do
    build(:room, clinic: clinic, department: department)
  end

  # ─── Associations ──────────────────────────────
  describe 'associations' do
    it { is_expected.to belong_to(:clinic) }
    it { is_expected.to belong_to(:department).optional }
  end

  # ─── Validations ───────────────────────────────
  describe 'validations' do
    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_presence_of(:room_number) }

    describe 'room_number uniqueness' do
      before do
        create(:room, clinic: clinic, department: department, room_number: '101')
      end

      it 'không cho phép trùng room_number trong cùng clinic' do
        dup = build(:room, clinic: clinic, department: department, room_number: '101')
        expect(dup).not_to be_valid
      end

      it 'cho phép cùng room_number ở clinic khác' do
        other_clinic = create(:clinic)
        room = build(:room, clinic: other_clinic, room_number: '101')
        expect(room).to be_valid
      end
    end
  end

  # ─── Enums ─────────────────────────────────────
  describe 'enums' do
    it do
      is_expected.to define_enum_for(:status)
        .with_values(available: 0, occupied: 1, maintenance: 2)
        .with_prefix(:status)
    end

    it do
      is_expected.to define_enum_for(:room_type)
        .with_values(consultation: 0, examination: 1, treatment: 2)
        .with_prefix(:room_type)
    end
  end

  # ─── Scopes ────────────────────────────────────
  describe 'scopes' do
    describe '.not_deleted' do
      it 'chỉ trả về room chưa xóa' do
        active  = create(:room, clinic: clinic, department: department, deleted_at: nil)
        deleted = create(:room, :deleted, clinic: clinic, department: department)

        expect(described_class.not_deleted).to     include(active)
        expect(described_class.not_deleted).not_to include(deleted)
      end
    end

    describe '.available_rooms' do
      it 'chỉ trả về room available' do
        available    = create(:room, clinic: clinic, department: department, status: :available)
        occupied     = create(:room, clinic: clinic, department: department, status: :occupied)

        expect(described_class.available_rooms).to     include(available)
        expect(described_class.available_rooms).not_to include(occupied)
      end
    end
  end

  # ─── Instance Methods ──────────────────────────
  describe '#soft_delete!' do
    it 'set deleted_at' do
      room = create(:room, clinic: clinic, department: department)
      expect { room.soft_delete! }.to change { room.deleted_at }.from(nil)
    end
  end
end