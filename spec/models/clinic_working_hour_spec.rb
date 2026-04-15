# frozen_string_literal: true

require 'rails_helper'

RSpec.describe ClinicWorkingHour, type: :model do
  let(:clinic) { create(:clinic) }

  # ─── Associations ──────────────────────────────
  describe 'associations' do
    it { is_expected.to belong_to(:clinic) }
  end

  # ─── Validations ───────────────────────────────
  describe 'validations' do
    it { is_expected.to validate_presence_of(:open_time) }
    it { is_expected.to validate_presence_of(:close_time) }

    describe 'day_of_week uniqueness scoped to clinic' do
      before { create(:clinic_working_hour, clinic: clinic, day_of_week: :monday) }

      it 'không cho phép trùng day_of_week trong cùng clinic' do
        dup = build(:clinic_working_hour, clinic: clinic, day_of_week: :monday)
        expect(dup).not_to be_valid
        expect(dup.errors[:day_of_week]).to be_present
      end

      it 'cho phép cùng day_of_week ở clinic khác' do
        other_clinic = create(:clinic)
        wh = build(:clinic_working_hour, clinic: other_clinic, day_of_week: :monday)
        expect(wh).to be_valid
      end
    end

    describe '#close_time_after_open_time' do
      context 'khi is_closed = false' do
        it 'invalid khi close_time < open_time' do
          wh = build(:clinic_working_hour,
            clinic:      clinic,
            day_of_week: :tuesday,
            open_time:   '17:00',
            close_time:  '08:00',
            is_closed:   false
          )
          expect(wh).not_to be_valid
          expect(wh.errors[:close_time]).to include('must be after open time')
        end

        it 'invalid khi close_time = open_time' do
          wh = build(:clinic_working_hour,
            clinic:      clinic,
            day_of_week: :wednesday,
            open_time:   '08:00',
            close_time:  '08:00',
            is_closed:   false
          )
          expect(wh).not_to be_valid
        end

        it 'valid khi close_time > open_time' do
          wh = build(:clinic_working_hour,
            clinic:      clinic,
            day_of_week: :thursday,
            open_time:   '08:00',
            close_time:  '17:00',
            is_closed:   false
          )
          expect(wh).to be_valid
        end
      end

      context 'khi is_closed = true' do
        it 'bỏ qua validation thời gian' do
          wh = build(:clinic_working_hour,
            clinic:      clinic,
            day_of_week: :sunday,
            open_time:   '17:00',
            close_time:  '08:00',
            is_closed:   true
          )
          expect(wh).to be_valid
        end
      end
    end
  end

  # ─── Enums ─────────────────────────────────────
  describe 'enums' do
    it do
      is_expected.to define_enum_for(:day_of_week).with_values(
        sunday: 0, monday: 1, tuesday: 2,
        wednesday: 3, thursday: 4, friday: 5, saturday: 6
      )
    end
  end

  # ─── Scopes ────────────────────────────────────
  describe 'scopes' do
    describe '.working_days' do
      it 'chỉ trả về ngày không đóng cửa' do
        open_day   = create(:clinic_working_hour, clinic: clinic, day_of_week: :monday, is_closed: false)
        closed_day = create(:clinic_working_hour, clinic: clinic, day_of_week: :sunday, is_closed: true)

        expect(described_class.working_days).to     include(open_day)
        expect(described_class.working_days).not_to include(closed_day)
      end
    end

    describe '.ordered' do
      it 'sắp xếp theo day_of_week' do
        friday = create(:clinic_working_hour, clinic: clinic, day_of_week: :friday)
        monday = create(:clinic_working_hour, clinic: clinic, day_of_week: :monday)
        result = described_class.ordered

        expect(result.index(monday)).to be < result.index(friday)
      end
    end
  end
end