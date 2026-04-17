# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Clinics::UpsertWorkingHoursService do
  let(:clinic) { create(:clinic) }

  let(:valid_params) do
    [
      { day_of_week: 1, open_time: '08:00', close_time: '17:00',
        slot_duration: 30, max_per_slot: 1, is_open: true },
      { day_of_week: 2, open_time: '08:00', close_time: '17:00',
        slot_duration: 30, max_per_slot: 1, is_open: true }
    ]
  end

  subject(:result) do
    described_class.call(clinic:, working_hours_params: valid_params)
  end

  context 'khi tạo mới working hours' do
    it 'trả về success' do
      expect(result.success?).to be true
    end

    it 'tạo working hours records' do
      expect { result }.to change(ClinicWorkingHour, :count).by(2)
    end

    it 'trả về tất cả working hours trong data' do
      expect(result.data.count).to eq(2)
    end
  end

  context 'khi update existing working hours' do
    before do
      create(:clinic_working_hour, clinic:, day_of_week: 1,
        open_time: '09:00', close_time: '18:00', slot_duration: 30)
    end

    it 'không tạo duplicate' do
      expect { result }.to change(ClinicWorkingHour, :count).by(1)
    end

    it 'update open_time của record cũ' do
      result
      wh = clinic.clinic_working_hours.find_by(day_of_week: 1)
      expect(wh.open_time.strftime('%H:%M')).to eq('08:00')
    end
  end

  context 'khi close_time <= open_time' do
    let(:valid_params) do
      [{ day_of_week: 1, open_time: '17:00', close_time: '08:00',
         slot_duration: 30, max_per_slot: 1, is_open: true }]
    end

    it 'trả về failure' do
      expect(result.failure?).to be true
    end

    it 'trả về error message từ validation' do
      expect(result.errors).to include(match(/Close time must be after open time/))
    end

    it 'không tạo record nào' do
      expect { result }.not_to change(ClinicWorkingHour, :count)
    end
  end

  context 'khi is_open = false' do
    let(:valid_params) do
      [{ day_of_week: 0, open_time: '08:00', close_time: '12:00',
         slot_duration: 30, max_per_slot: 1, is_open: false }]
    end

    it 'trả về success dù close < open không validate' do
      # Sunday closed → không validate time
      params = [{ day_of_week: 0, open_time: '17:00', close_time: '08:00',
                  slot_duration: 30, max_per_slot: 1, is_open: false }]
      result = described_class.call(clinic:, working_hours_params: params)
      expect(result.success?).to be true
    end
  end
end