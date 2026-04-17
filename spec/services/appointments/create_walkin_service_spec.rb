# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Appointments::CreateWalkinService do
  let(:clinic)         { create(:clinic) }
  let(:doctor_profile) { create(:doctor_profile, clinic:) }
  let(:patient)        { create(:user) }
  let(:room)           { create(:room, clinic:) }
  let(:receptionist)   { create(:user, :receptionist).tap { |u| u.remove_role(:patient) } }

  let(:valid_params) do
    {
      clinic_id:         clinic.id,
      doctor_profile_id: doctor_profile.id,
      patient_id:        patient.id,
      room_id:           room.id,
      notes:             'Walk-in patient'
    }
  end

  subject(:result) do
    described_class.call(params: valid_params, created_by: receptionist)
  end

  # ─── Success ─────────────────────────────────────────────────────
  context 'khi params hợp lệ' do
    it 'trả về success' do
      expect(result.success?).to be true
    end

    it 'tạo appointment mới' do
      expect { result }.to change(Appointment, :count).by(1)
    end

    it 'appointment_type là walk_in' do
      expect(result.data.appointment_type).to eq('walk_in')
    end

    it 'status là confirmed' do
      expect(result.data.status).to eq('confirmed')
    end

    it 'assign queue_number' do
      result
      expect(result.data.queue_number).to be_present
      expect(result.data.queue_number).to eq(1)
    end

    it 'queue_number tăng dần trong ngày' do
      described_class.call(params: valid_params, created_by: receptionist)
      result2 = described_class.call(params: valid_params, created_by: receptionist)
      expect(result2.data.queue_number).to eq(2)
    end

    it 'scheduled_date là hôm nay' do
      expect(result.data.scheduled_date).to eq(Date.current)
    end
  end

  # ─── Không cần slot ───────────────────────────────────────────────
  context 'khi không truyền appointment_slot_id' do
    it 'không cần slot để tạo' do
      expect { result }.to change(Appointment, :count).by(1)
    end

    it 'appointment_slot là nil' do
      expect(result.data.appointment_slot_id).to be_nil
    end
  end
end