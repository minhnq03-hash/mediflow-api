# frozen_string_literal: true

require 'rails_helper'

RSpec.describe DoctorRatingSerializer do
  let(:clinic)         { create(:clinic) }
  let(:doctor_profile) { create(:doctor_profile, clinic:) }
  let(:patient)        { create(:user) }
  let(:appointment) do
    appt = build(:appointment, :completed,
      doctor_profile:, patient:, clinic:
    )
    appt.save(validate: false)
    appt
  end
  let(:rating) do
    create(:doctor_rating,
      appointment:,
      doctor_profile:,
      patient:,
      rating:  5,
      comment: 'Bác sĩ rất tận tâm',
      status:  :published
    )
  end

  subject(:result) { described_class.render_as_hash(rating) }

  describe 'fields' do
    it 'includes id'               do expect(result[:id]).to eq(rating.id) end
    it 'includes doctor_profile_id' do expect(result[:doctor_profile_id]).to eq(doctor_profile.id) end
    it 'includes rating'           do expect(result[:rating]).to eq(5) end
    it 'includes comment'          do expect(result[:comment]).to eq('Bác sĩ rất tận tâm') end
    it 'includes status'           do expect(result[:status]).to eq('published') end
    it 'includes created_at'       do expect(result[:created_at]).to be_present end

    it 'includes patient_name từ patient' do
      expect(result[:patient_name]).to eq(patient.full_name)
    end

    # ✅ avatar không phải avatar_url
    it 'includes patient_avatar từ patient.avatar' do
      expect(result).to have_key(:patient_avatar)
      expect(result[:patient_avatar]).to eq(patient.avatar)
    end

    it 'không expose patient_id trực tiếp' do
      expect(result).not_to have_key(:patient_id)
    end
  end
end