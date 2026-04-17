# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Room, type: :model do
  let(:clinic)     { create(:clinic) }
  let(:department) { create(:department, clinic:) }
  let(:room)       { create(:room, clinic:, department:) }

  # ─── Associations ────────────────────────────────────────────────
  describe 'associations' do
    it { is_expected.to belong_to(:clinic) }
    it { is_expected.to belong_to(:department).optional }
    it { is_expected.to have_many(:doctor_schedules) }
    it { is_expected.to have_many(:appointment_slots) }
    it { is_expected.to have_many(:appointments) }
  end

  # ─── Validations ─────────────────────────────────────────────────
  describe 'validations' do
    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_presence_of(:room_type) }
    it { is_expected.to validate_presence_of(:status) }

    context 'name uniqueness per clinic' do
      before { create(:room, clinic:, name: 'Room 101') }

      it 'rejects duplicate name in same clinic' do
        dup = build(:room, clinic:, name: 'Room 101')
        expect(dup).not_to be_valid
        expect(dup.errors[:name]).to be_present
      end

      it 'allows same name in different clinic' do
        other = build(:room, clinic: create(:clinic), name: 'Room 101')
        expect(other).to be_valid
      end
    end
  end

  # ─── Enums ───────────────────────────────────────────────────────
  describe 'enums' do
    describe 'room_type' do
      it 'defines correct values' do
        expect(described_class.room_types.keys).to match_array(%w[examination surgery lab])
      end

      it 'accepts examination' do
        expect(build(:room, clinic:, room_type: :examination)).to be_valid
      end

      it 'accepts surgery' do
        expect(build(:room, clinic:, room_type: :surgery)).to be_valid
      end

      it 'accepts lab' do
        expect(build(:room, clinic:, room_type: :lab)).to be_valid
      end
    end

    describe 'status' do
      it 'defines correct values' do
        expect(described_class.statuses.keys).to match_array(%w[available occupied maintenance])
      end
    end
  end

  # ─── Scopes ──────────────────────────────────────────────────────
  describe 'scopes' do
    describe '.not_deleted' do
      it 'excludes soft deleted rooms' do
        active  = create(:room, clinic:, deleted_at: nil)
        deleted = create(:room, clinic:, deleted_at: Time.current)

        expect(described_class.not_deleted).to     include(active)
        expect(described_class.not_deleted).not_to include(deleted)
      end
    end

    describe '.available' do
      it 'returns only available non-deleted rooms' do
        available    = create(:room, clinic:, status: :available)
        occupied     = create(:room, clinic:, status: :occupied)
        soft_deleted = create(:room, clinic:, status: :available, deleted_at: Time.current)

        expect(described_class.available).to     include(available)
        expect(described_class.available).not_to include(occupied)
        expect(described_class.available).not_to include(soft_deleted)
      end
    end

    describe '.ordered' do
      it 'orders by name ascending' do
        room_b = create(:room, clinic:, name: 'Room B')
        room_a = create(:room, clinic:, name: 'Room A')

        expect(described_class.ordered.first).to eq(room_a)
        expect(described_class.ordered.last).to  eq(room_b)
      end
    end
  end

  # ─── Instance methods ────────────────────────────────────────────
  describe '#soft_delete!' do
    it 'sets deleted_at' do
      expect { room.soft_delete! }
        .to change { room.reload.deleted_at }.from(nil)
    end
  end
end