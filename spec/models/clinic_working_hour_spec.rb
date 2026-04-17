# frozen_string_literal: true

require 'rails_helper'

RSpec.describe ClinicWorkingHour, type: :model do
  let(:clinic) { create(:clinic) }

  describe 'associations' do
    it { is_expected.to belong_to(:clinic) }
  end

  describe 'validations' do
    it { is_expected.to validate_presence_of(:open_time) }
    it { is_expected.to validate_presence_of(:close_time) }

    it 'validates day_of_week in 0..6' do
      valid   = build(:clinic_working_hour, clinic:, day_of_week: 1)
      invalid = build(:clinic_working_hour, clinic:, day_of_week: 7)
      expect(valid).to   be_valid
      expect(invalid).not_to be_valid
    end

    it 'validates slot_duration in [15,20,30,45,60]' do
      valid   = build(:clinic_working_hour, clinic:, day_of_week: 1, slot_duration: 30)
      invalid = build(:clinic_working_hour, clinic:, day_of_week: 2, slot_duration: 25)
    
      expect(valid).to   be_valid
      expect(invalid).not_to be_valid
    end

    context 'uniqueness day_of_week scoped to clinic' do
      # ✅ Dùng integer 1 thay vì symbol :monday
      before { create(:clinic_working_hour, clinic:, day_of_week: 1) }

      it 'không cho phép trùng day_of_week trong cùng clinic' do
        dup = build(:clinic_working_hour, clinic:, day_of_week: 1)
        expect(dup).not_to be_valid
      end

      it 'cho phép cùng day_of_week ở clinic khác' do
        other = build(:clinic_working_hour, clinic: create(:clinic), day_of_week: 1)
        expect(other).to be_valid
      end
    end

    context '#close_time_after_open_time' do
      context 'khi is_open = true' do
        it 'invalid khi close_time <= open_time' do
          wh = build(:clinic_working_hour, clinic:,
            day_of_week: 2, open_time: '17:00', close_time: '08:00', is_open: true
          )
          expect(wh).not_to be_valid
          expect(wh.errors[:close_time]).to be_present
        end

        it 'valid khi close_time > open_time' do
          wh = build(:clinic_working_hour, clinic:,
            day_of_week: 2, open_time: '08:00', close_time: '17:00', is_open: true
          )
          expect(wh).to be_valid
        end
      end

      context 'khi is_open = false' do
        it 'bỏ qua validation thời gian' do
          wh = build(:clinic_working_hour, clinic:,
            day_of_week: 3, open_time: '17:00', close_time: '08:00', is_open: false
          )
          # is_open = false → không validate time
          wh.valid?
          expect(wh.errors[:close_time]).to be_empty
        end
      end
    end
  end

  describe 'scopes' do
    describe '.open_days' do
      it 'chỉ trả về ngày mở cửa' do
        open_day   = create(:clinic_working_hour, clinic:, day_of_week: 1, is_open: true)
        closed_day = create(:clinic_working_hour, clinic:, day_of_week: 2, is_open: false)

        expect(described_class.open_days).to     include(open_day)
        expect(described_class.open_days).not_to include(closed_day)
      end
    end

    describe '.ordered' do
      it 'sắp xếp theo day_of_week' do
        friday  = create(:clinic_working_hour, clinic:, day_of_week: 5)
        monday  = create(:clinic_working_hour, clinic:, day_of_week: 1)

        expect(described_class.ordered.first).to eq(monday)
      end
    end
  end

  describe '#day_name' do
    it 'trả về tên đúng' do
      wh = build(:clinic_working_hour, day_of_week: 1)
      expect(wh.day_name).to eq('Monday')
    end
  end

  describe '#slots_for_day' do
    context 'khi is_open = true' do
      let(:wh) do
        build(:clinic_working_hour,
          open_time: '08:00', close_time: '09:00',
          slot_duration: 30, is_open: true
        )
      end

      it 'trả về đúng số slots' do
        expect(wh.slots_for_day.size).to eq(2)
      end
    end

    context 'khi is_open = false' do
      it 'trả về mảng rỗng' do
        wh = build(:clinic_working_hour, is_open: false)
        expect(wh.slots_for_day).to eq([])
      end
    end
  end
end