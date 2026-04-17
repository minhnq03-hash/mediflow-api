# frozen_string_literal: true

require 'rails_helper'

RSpec.describe DoctorProfileSerializer do
  let(:clinic)     { create(:clinic) }
  let(:department) { create(:department, clinic:) }
  let(:user)       { create(:user, :doctor, clinic:) }
  let(:profile) do
    create(:doctor_profile,
      user:,
      clinic:,
      department:,
      specialization:   'Cardiology',
      license_number:   'VN-001',
      consultation_fee: 300_000
    )
  end

  subject(:result) { described_class.render_as_hash(profile) }

  describe 'fields' do
    it 'bao gồm id'               do expect(result[:id]).to eq(profile.id) end
    it 'bao gồm specialization'   do expect(result[:specialization]).to eq('Cardiology') end
    it 'bao gồm license_number'   do expect(result[:license_number]).to eq('VN-001') end
    it 'bao gồm consultation_fee' do expect(result[:consultation_fee]).to eq(300_000) end
    it 'bao gồm clinic_id'        do expect(result[:clinic_id]).to eq(clinic.id) end
    it 'bao gồm department_id'    do expect(result[:department_id]).to eq(department.id) end
    it 'bao gồm status'           do expect(result[:status]).to eq('active') end
    it 'bao gồm years_of_experience' do expect(result[:years_of_experience]).to be_present end

    # ✅ đổi doctor_name → full_name
    it 'bao gồm full_name từ user' do
      expect(result[:full_name]).to eq(user.full_name)
    end

    it 'KHÔNG có doctor_name (đã đổi sang full_name)' do
      expect(result).not_to have_key(:doctor_name)
    end

    it 'bao gồm email từ user' do
      expect(result[:email]).to eq(user.email)
    end

    it 'bao gồm phone từ user' do
      expect(result[:phone]).to eq(user.phone)
    end
  end
end