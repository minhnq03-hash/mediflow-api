# frozen_string_literal: true

require 'rails_helper'

RSpec.describe DoctorSchedule, type: :model do
  let(:clinic)         { create(:clinic) }
  let(:doctor_profile) { create(:doctor_profile, clinic:) }

  # Working hour Monday 08:00-17:00
  let!(:working_hour) do
    create(:clinic_working_hour,
      clinic:,
      day_of_week:   1,
      open_time:     '08:00',
      close_time:    '17:00',
      slot_duration: 30,
      is_open:       true
    )
  end

  # Valid schedule factory default
  let(:valid_schedule) do
    build(:doctor_schedule,
      doctor_profile:,
      day_of_week:    1,
      start_time:     '09:00',
      end_time:       '16:00',
      effective_from: Date.current
    )
  end

  # ─── Associations ────────────────────────────────────────────────
  describe 'associations' do
    it { is_expected.to belong_to(:doctor_profile) }
    it { is_expected.to belong_to(:room).optional }
  end

  # ─── Validations cơ bản ──────────────────────────────────────────
  describe 'validations' do
    it { is_expected.to validate_presence_of(:start_time) }
    it { is_expected.to validate_presence_of(:end_time) }
    it { is_expected.to validate_presence_of(:effective_from) }

    it 'validates day_of_week inclusion in 0..6' do
      valid   = build(:doctor_schedule, doctor_profile:, day_of_week: 1, effective_from: Date.current)
      invalid = build(:doctor_schedule, doctor_profile:, day_of_week: 7, effective_from: Date.current)

      expect(valid).to   be_valid
      expect(invalid).not_to be_valid
      expect(invalid.errors[:day_of_week]).to be_present
    end

    it 'validates max_patients greater than 0' do
      schedule = build(:doctor_schedule, doctor_profile:, day_of_week: 1,
                       max_patients: 0, effective_from: Date.current)
      expect(schedule).not_to be_valid
      expect(schedule.errors[:max_patients]).to be_present
    end
  end

  # ─── #end_after_start ────────────────────────────────────────────
  describe '#end_after_start' do
    context 'khi end_time trước start_time' do
      it 'invalid' do
        schedule = build(:doctor_schedule,
          doctor_profile:,
          day_of_week: 1,
          start_time:  '16:00',
          end_time:    '08:00',
          effective_from: Date.current
        )
        expect(schedule).not_to be_valid
        expect(schedule.errors[:end_time]).to include('must be after start time')
      end
    end

    context 'khi end_time bằng start_time' do
      it 'invalid' do
        schedule = build(:doctor_schedule,
          doctor_profile:,
          day_of_week: 1,
          start_time:  '09:00',
          end_time:    '09:00',
          effective_from: Date.current
        )
        expect(schedule).not_to be_valid
        expect(schedule.errors[:end_time]).to include('must be after start time')
      end
    end

    context 'khi end_time sau start_time' do
      it 'valid' do
        expect(valid_schedule).to be_valid
      end
    end
  end

  # ─── #within_clinic_working_hours ────────────────────────────────
  describe '#within_clinic_working_hours' do
    context 'khi schedule trong giờ clinic' do
      it 'valid' do
        expect(valid_schedule).to be_valid
      end
    end

    context 'khi không có working_hour cho ngày đó' do
      it 'invalid với error clinic is closed' do
        schedule = build(:doctor_schedule,
          doctor_profile:,
          day_of_week:    2,  # Tuesday - không có working hour
          start_time:     '09:00',
          end_time:       '16:00',
          effective_from: Date.current
        )
        expect(schedule).not_to be_valid
        expect(schedule.errors[:day_of_week]).to include('clinic is closed on this day')
      end
    end

    context 'khi clinic đóng cửa ngày đó (is_open: false)' do
      before { working_hour.update!(is_open: false) }

      it 'invalid với error clinic is closed' do
        schedule = build(:doctor_schedule,
          doctor_profile:,
          day_of_week:    1,
          start_time:     '09:00',
          end_time:       '16:00',
          effective_from: Date.current
        )
        expect(schedule).not_to be_valid
        expect(schedule.errors[:day_of_week]).to include('clinic is closed on this day')
      end
    end

    context 'khi start_time trước giờ mở cửa clinic' do
      it 'invalid với error message chứa giờ clinic' do
        schedule = build(:doctor_schedule,
          doctor_profile:,
          day_of_week:    1,
          start_time:     '07:00',  # trước 08:00
          end_time:       '16:00',
          effective_from: Date.current
        )
        expect(schedule).not_to be_valid
        expect(schedule.errors[:base].first).to include('08:00')
        expect(schedule.errors[:base].first).to include('17:00')
      end
    end

    context 'khi end_time sau giờ đóng cửa clinic' do
      it 'invalid với error message chứa giờ clinic' do
        schedule = build(:doctor_schedule,
          doctor_profile:,
          day_of_week:    1,
          start_time:     '09:00',
          end_time:       '18:00',  # sau 17:00
          effective_from: Date.current
        )
        expect(schedule).not_to be_valid
        expect(schedule.errors[:base].first).to include('08:00')
        expect(schedule.errors[:base].first).to include('17:00')
      end
    end

    context 'khi start_time và end_time đúng bằng giờ clinic' do
      it 'valid - boundary case' do
        schedule = build(:doctor_schedule,
          doctor_profile:,
          day_of_week:    1,
          start_time:     '08:00',  # đúng open_time
          end_time:       '17:00',  # đúng close_time
          effective_from: Date.current
        )
        expect(schedule).to be_valid
      end
    end
  end

  # ─── Scopes ──────────────────────────────────────────────────────
  describe 'scopes' do
    describe '.active' do
      it 'chỉ trả về schedule đang active' do
        active = create(:doctor_schedule,
          doctor_profile:,
          day_of_week:    1,
          start_time:     '09:00',
          end_time:       '16:00',
          is_active:      true,
          effective_from: Date.current
        )
    
        # ✅ Tạo working_hour cho day 2 trước khi tạo schedule
        create(:clinic_working_hour,
          clinic:,
          day_of_week:   2,
          open_time:     '08:00',
          close_time:    '17:00',
          is_open:       true,
          slot_duration: 30
        )
    
        inactive = create(:doctor_schedule,
          doctor_profile:,
          day_of_week:    2,
          start_time:     '09:00',
          end_time:       '16:00',
          is_active:      false,
          effective_from: Date.current
        )
    
        expect(described_class.active).to     include(active)
        expect(described_class.active).not_to include(inactive)
      end
    end

    describe '.for_day' do
      it 'filter theo day_of_week và chỉ active' do
        monday  = create(:doctor_schedule, doctor_profile:, day_of_week: 1,
                          start_time: '09:00', end_time: '16:00',
                          is_active: true, effective_from: Date.current)

        # Tạo working hour cho Tuesday
        create(:clinic_working_hour, clinic:, day_of_week: 2,
               open_time: '08:00', close_time: '17:00', is_open: true)
        tuesday = create(:doctor_schedule, doctor_profile:, day_of_week: 2,
                          start_time: '09:00', end_time: '16:00',
                          is_active: true, effective_from: Date.current)

        expect(described_class.for_day(1)).to     include(monday)
        expect(described_class.for_day(1)).not_to include(tuesday)
      end
    end

    describe '.current' do
      it 'trả về schedule còn hiệu lực' do
        current_schedule = create(:doctor_schedule,
          doctor_profile:,
          day_of_week:    1,
          start_time:     '09:00',
          end_time:       '16:00',
          is_active:      true,
          effective_from: Date.current - 1.week,
          effective_to:   nil
        )
        expired_schedule = create(:doctor_schedule,
          doctor_profile:,
          day_of_week:    1,
          start_time:     '09:00',
          end_time:       '16:00',
          is_active:      true,
          effective_from: Date.current - 1.month,
          effective_to:   Date.current - 1.day
        )

        expect(described_class.current).to     include(current_schedule)
        expect(described_class.current).not_to include(expired_schedule)
      end

      it 'trả về schedule chưa có hiệu lực (effective_from tương lai)' do
        future_schedule = create(:doctor_schedule,
          doctor_profile:,
          day_of_week:    1,
          start_time:     '09:00',
          end_time:       '16:00',
          is_active:      true,
          effective_from: Date.current + 7.days
        )

        expect(described_class.current).not_to include(future_schedule)
      end
    end
  end

  # ─── Instance methods ────────────────────────────────────────────
  describe '#day_name' do
    it 'trả về đúng tên ngày' do
      schedule = build(:doctor_schedule, day_of_week: 1)
      expect(schedule.day_name).to eq('Monday')
    end

    it 'trả về Sunday cho day_of_week = 0' do
      schedule = build(:doctor_schedule, day_of_week: 0)
      expect(schedule.day_name).to eq('Sunday')
    end

    it 'trả về Saturday cho day_of_week = 6' do
      schedule = build(:doctor_schedule, day_of_week: 6)
      expect(schedule.day_name).to eq('Saturday')
    end
  end
end