# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Doctors::GenerateSlotsService do
  let(:clinic)         { create(:clinic) }
  let(:doctor_profile) { create(:doctor_profile, clinic:) }
  let(:room)           { create(:room, clinic:) }
  let(:monday)         { Date.current.next_occurring(:monday) }

  # Working hours: Mon-Fri 08:00-09:00, 30min slots
  let!(:working_hour) do
    create(:clinic_working_hour,
      clinic:       clinic,
      day_of_week:  1,
      open_time:    '08:00',
      close_time:   '09:00',
      slot_duration: 30,
      max_per_slot:  1,
      is_open:       true
    )
  end

  let!(:doctor_schedule) do
    create(:doctor_schedule,
      doctor_profile:,
      room:,
      day_of_week:    1,
      start_time:     '08:00',
      end_time:       '09:00',
      effective_from: Date.current
    )
  end

  subject(:result) { described_class.call(doctor_profile:, date: monday) }

  # ─── Success ─────────────────────────────────────────────────────
  context 'khi tất cả điều kiện hợp lệ' do
    it 'trả về success' do
      expect(result.success?).to be true
    end

    it 'tạo đúng số slots' do
      result
      expect(AppointmentSlot.for_doctor(doctor_profile.id).for_date(monday).count).to eq(2)
    end

    it 'slots có đúng start_time và end_time' do
      result
      times = AppointmentSlot.for_doctor(doctor_profile.id)
                             .for_date(monday)
                             .order(:start_time)
                             .pluck(:start_time)
      expect(times.map { |t| t.strftime('%H:%M') }).to eq(%w[08:00 08:30])
    end

    it 'không tạo duplicate slots khi gọi lại' do
      described_class.call(doctor_profile:, date: monday)
      expect { result }.not_to change(AppointmentSlot, :count)
    end
  end

  # ─── Clinic closed ────────────────────────────────────────────────
  context 'khi clinic đóng cửa ngày đó' do
    before { working_hour.update!(is_open: false) }

    it 'trả về failure' do
      expect(result.failure?).to be true
    end

    it 'không tạo slot' do
      expect { result }.not_to change(AppointmentSlot, :count)
    end

    it 'trả về error message' do
      expect(result.errors).to include('Clinic closed on this day')
    end
  end

  # ─── Holiday ──────────────────────────────────────────────────────
  context 'khi là ngày lễ' do
    before { create(:clinic_holiday, clinic:, date: monday) }

    it 'trả về failure' do
      expect(result.failure?).to be true
    end

    it 'trả về error: Holiday' do
      expect(result.errors).to include('Holiday')
    end
  end

  # ─── No schedule ──────────────────────────────────────────────────
  context 'khi doctor không có schedule ngày đó' do
    before { doctor_schedule.update!(is_active: false) }

    it 'trả về failure' do
      expect(result.failure?).to be true
    end

    it 'trả về error message' do
      expect(result.errors).to include('No schedule for this day')
    end
  end

  # ─── Doctor on leave ──────────────────────────────────────────────
  context 'khi doctor có approved leave' do
    before do
      create(:leave_request, :approved,
        doctor_profile:,
        start_date: monday,
        end_date:   monday
      )
    end

    it 'trả về failure' do
      expect(result.failure?).to be true
    end

    it 'trả về error message' do
      expect(result.errors).to include('Doctor on approved leave')
    end
  end
end