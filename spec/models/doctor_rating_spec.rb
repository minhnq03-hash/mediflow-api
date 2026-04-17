# frozen_string_literal: true

require 'rails_helper'

RSpec.describe DoctorRating, type: :model do
  let(:clinic)         { create(:clinic) }
  let(:doctor_profile) { create(:doctor_profile, clinic:) }
  let(:patient)        { create(:user) }
  let(:appointment) do
    create(:appointment, :completed,
      doctor_profile:,
      patient:,
      clinic:
    )
  end

  describe 'associations' do
    it { is_expected.to belong_to(:doctor_profile) }
    it { is_expected.to belong_to(:patient).class_name('User') }
    it { is_expected.to belong_to(:appointment) }
  end

  describe 'validations' do
    it { is_expected.to validate_presence_of(:rating) }

    it 'validates rating in 1..5' do
      expect(build(:doctor_rating, appointment:, rating: 0)).not_to be_valid
      expect(build(:doctor_rating, appointment:, rating: 6)).not_to be_valid
      expect(build(:doctor_rating, appointment:, rating: 5)).to be_valid
    end

    context 'uniqueness per appointment' do
      before { create(:doctor_rating, appointment:) }

      it 'không cho rate 2 lần cùng appointment' do
        dup = build(:doctor_rating, appointment:)
        expect(dup).not_to be_valid
        expect(dup.errors[:appointment_id]).to be_present
      end
    end

    context 'patient_owns_appointment' do
      it 'invalid khi không phải patient của appointment' do
        other = create(:user)
        # ✅ Build trực tiếp không qua factory hook
        rating = DoctorRating.new(
          appointment:    appointment,
          doctor_profile: doctor_profile,
          patient:        other,  # ← khác với appointment.patient
          rating:         5
        )
        expect(rating).not_to be_valid
        expect(rating.errors[:base]).to include(/only rate your own/)
      end
    end

    context 'appointment_completed' do
      it 'invalid khi appointment chưa completed' do
        pending_appt = create(:appointment, :confirmed,
          doctor_profile:, patient:, clinic:
        )
        rating = build(:doctor_rating,
          appointment: pending_appt,
          patient:
        )
        expect(rating).not_to be_valid
        expect(rating.errors[:base]).to include(/completed appointments/)
      end
    end

    context 'patient_not_doctor' do
      it 'invalid khi doctor tự rate mình' do
        doctor_user = doctor_profile.user
        appt = create(:appointment, :completed,
          doctor_profile:,
          patient: doctor_user,
          clinic:
        )
        rating = build(:doctor_rating,
          appointment: appt,
          patient:     doctor_user
        )
        expect(rating).not_to be_valid
        expect(rating.errors[:base]).to include(/cannot rate themselves/)
      end
    end
  end

  describe '.average_for' do
    it 'tính đúng average rating' do
      appt1 = create(:appointment, :completed, doctor_profile:, patient:, clinic:)
      appt2 = create(:appointment, :completed, doctor_profile:, patient: create(:user), clinic:)

      create(:doctor_rating, appointment: appt1, patient:, rating: 4)
      create(:doctor_rating, appointment: appt2, patient: appt2.patient, rating: 5)

      expect(described_class.average_for(doctor_profile.id)).to eq(4.5)
    end

    it 'trả về 0 khi không có rating' do
      expect(described_class.average_for(doctor_profile.id)).to eq(0.0)
    end
  end

  describe 'callbacks' do
    context 'after commit' do
      it 'enqueues refresh rating cache through debounce service' do
        clinic = create(:clinic)
        department = create(:department, clinic: clinic)
        doctor_user = create(:user, :doctor, clinic: clinic)
        patient_user = create(:user, :patient)
  
        doctor_profile = create(
          :doctor_profile,
          user: doctor_user,
          clinic: clinic,
          department: department,
          status: :active
        )
  
        appointment = create(
          :appointment,
          patient: patient_user,
          doctor_profile: doctor_profile,
          clinic: clinic,
          status: :completed
        )
  
        allow(Doctors::EnqueueRefreshRatingCacheService).to receive(:call)
  
        create(
          :doctor_rating,
          doctor_profile: doctor_profile,
          patient: patient_user,
          appointment: appointment,
          rating: 5,
          status: :published
        )
  
        expect(Doctors::EnqueueRefreshRatingCacheService).to have_received(:call).with(
          doctor_profile_id: doctor_profile.id
        )
      end
    end
  end
end