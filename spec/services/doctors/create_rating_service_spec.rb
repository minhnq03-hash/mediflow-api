# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Doctors::CreateRatingService do
  let(:clinic)         { create(:clinic) }
  let(:doctor_profile) { create(:doctor_profile, clinic:) }
  let(:patient)        { create(:user) }
  let(:completed_appt) do
    create(:appointment, :completed,
      doctor_profile:, patient:, clinic:
    )
  end

  subject(:result) do
    described_class.call(
      patient:        patient,
      appointment_id: completed_appt.id,
      rating:         5,
      comment:        'Rất tốt!'
    )
  end

  context 'khi hợp lệ' do
    it 'trả về success' do
      expect(result.success?).to be true
    end

    it 'tạo rating' do
      expect { result }.to change(DoctorRating, :count).by(1)
    end

    it 'lưu đúng rating và comment' do
      expect(result.data.rating).to  eq(5)
      expect(result.data.comment).to eq('Rất tốt!')
    end
  end

  context 'khi appointment không phải của patient' do
    let(:other_patient) { create(:user) }
    subject(:result) do
      described_class.call(
        patient:        other_patient,
        appointment_id: completed_appt.id,
        rating:         5
      )
    end

    it 'trả về failure' do
      expect(result.failure?).to be true
    end

    it 'trả về error message' do
      expect(result.errors).to include('Not your appointment')
    end
  end

  context 'khi appointment chưa completed' do
    let(:pending_appt) do
      create(:appointment, :confirmed, doctor_profile:, patient:, clinic:)
    end

    subject(:result) do
      described_class.call(
        patient:        patient,
        appointment_id: pending_appt.id,
        rating:         5
      )
    end

    it 'trả về failure' do
      expect(result.failure?).to be true
    end

    it 'trả về error message' do
      expect(result.errors).to include('Appointment not completed')
    end
  end

  context 'khi đã rate rồi' do
    before { create(:doctor_rating, appointment: completed_appt, patient:) }

    it 'trả về failure' do
      expect(result.failure?).to be true
    end

    it 'trả về error message' do
      expect(result.errors).to include('Already rated this appointment')
    end
  end

  context 'khi appointment không tồn tại' do
    subject(:result) do
      described_class.call(patient:, appointment_id: 99_999, rating: 5)
    end

    it 'trả về failure' do
      expect(result.failure?).to be true
    end
  end
end