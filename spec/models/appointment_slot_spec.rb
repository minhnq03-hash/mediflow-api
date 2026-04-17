# frozen_string_literal: true

require 'rails_helper'

RSpec.describe AppointmentSlot, type: :model do
  let(:slot) { create(:appointment_slot) }

  describe 'associations' do
    it { is_expected.to belong_to(:doctor_profile) }
    it { is_expected.to belong_to(:room).optional }
    it { is_expected.to have_many(:appointments) }
  end

  describe 'validations' do
    it { is_expected.to validate_presence_of(:slot_date) }
    it { is_expected.to validate_presence_of(:start_time) }
    it { is_expected.to validate_presence_of(:end_time) }
  end

  describe 'scopes' do
    describe '.available' do
      it 'chỉ trả về slot available chưa full' do
        available = create(:appointment_slot,
          status: :available, booked_count: 0, max_capacity: 1
        )
        held = create(:appointment_slot, :held)
        full = create(:appointment_slot, :full)

        expect(described_class.available).to     include(available)
        expect(described_class.available).not_to include(held)
        expect(described_class.available).not_to include(full)
      end

      it 'không trả về slot hôm nay đã qua hơn 2h' do
        # ✅ Fix time để test ổn định
        travel_to(Time.zone.parse('2026-04-21 15:00:00')) do
          past_slot = create(:appointment_slot,
            slot_date:    Date.current,
            start_time:   '08:00',  # 08:00 < 17:00 (15:00 + 2h) → past
            status:       :available,
            booked_count: 0
          )
          expect(described_class.available).not_to include(past_slot)
        end
      end

      it 'trả về slot hôm nay chưa qua 2h' do
        travel_to(Time.zone.parse('2026-04-21 08:00:00')) do
          future_slot = create(:appointment_slot,
            slot_date:    Date.current,
            start_time:   '12:00',  # 12:00 > 10:00 (08:00 + 2h) → future
            status:       :available,
            booked_count: 0
          )
          expect(described_class.available).to include(future_slot)
        end
      end

      it 'trả về slot ngày mai bất kể giờ' do
        tomorrow_slot = create(:appointment_slot,
          slot_date:    Date.current + 1.day,
          start_time:   '08:00',
          status:       :available,
          booked_count: 0
        )
        expect(described_class.available).to include(tomorrow_slot)
      end
    end

    describe '.expired_held' do
      it 'trả về slot held đã hết hạn' do
        expired = create(:appointment_slot, status: :held, held_until: 1.minute.ago)
        active  = create(:appointment_slot, :held)

        expect(described_class.expired_held).to     include(expired)
        expect(described_class.expired_held).not_to include(active)
      end
    end
  end

  describe '#available?' do
    it 'true khi status available và chưa full' do
      expect(slot.available?).to be true
    end

    it 'false khi status held' do
      slot.update!(status: :held)
      expect(slot.available?).to be false
    end

    it 'false khi booked_count = max_capacity' do
      slot.update!(booked_count: slot.max_capacity)
      expect(slot.available?).to be false
    end
  end

  describe '#hold!' do
    it 'set status thành held' do
      slot.hold!
      expect(slot.reload.status).to eq('held')
    end

    it 'set held_until 10 phút từ bây giờ' do
      travel_to(Time.current) do
        slot.hold!
        expect(slot.reload.held_until).to be_within(1.second).of(10.minutes.from_now)
      end
    end
  end

  describe '#release!' do
    let(:held_slot) { create(:appointment_slot, :held, booked_count: 1) }

    it 'set status thành available' do
      held_slot.release!
      expect(held_slot.reload.status).to eq('available')
    end

    it 'clear held_until' do
      held_slot.release!
      expect(held_slot.reload.held_until).to be_nil
    end

    it 'reset booked_count về 0' do
      held_slot.release!
      expect(held_slot.reload.booked_count).to eq(0)
    end
  end

  describe '#book!' do
    it 'increment booked_count' do
      expect { slot.book! }.to change { slot.reload.booked_count }.by(1)
    end

    it 'set status booked khi full' do
      slot.update!(max_capacity: 1, booked_count: 0)
      slot.book!
      expect(slot.reload.status).to eq('booked')
    end

    it 'raise error khi slot đã booked' do
      slot.update!(status: :booked, booked_count: 1)
      expect { slot.book! }.to raise_error('Slot not available')
    end

    it 'không raise khi slot held (hold trước book là đúng flow)' do
      slot.update!(status: :held)
      expect { slot.book! }.not_to raise_error
    end
  end

  describe '#remaining' do
    it 'trả về số chỗ còn lại' do
      slot.update!(max_capacity: 3, booked_count: 1)
      expect(slot.remaining).to eq(2)
    end

    it 'trả về 0 khi full' do
      slot.update!(max_capacity: 1, booked_count: 1)
      expect(slot.remaining).to eq(0)
    end
  end

  describe '#full?' do
    it 'true khi booked_count = max_capacity' do
      slot.update!(max_capacity: 1, booked_count: 1)
      expect(slot.full?).to be true
    end

    it 'false khi chưa full' do
      expect(slot.full?).to be false
    end
  end
end