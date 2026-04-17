# frozen_string_literal: true

require 'rails_helper'

RSpec.describe PatientProfileSerializer do
  let(:user)    { create(:user, :patient) }
  let(:profile) do
    create(:patient_profile,
      user:                   user,
      blood_type:             'O+',
      allergies:              'Penicillin',
      emergency_contact_name: 'John Doe',
      insurance_number:       'INS-001'
    )
  end

  describe 'default view' do
    subject(:result) { described_class.render_as_hash(profile) }

    it 'bao gồm id'                     do expect(result[:id]).to eq(profile.id) end
    it 'bao gồm blood_type'             do expect(result[:blood_type]).to eq('O+') end
    it 'bao gồm allergies'              do expect(result[:allergies]).to eq('Penicillin') end
    it 'bao gồm emergency_contact_name' do expect(result[:emergency_contact_name]).to eq('John Doe') end
    it 'bao gồm insurance_number'       do expect(result[:insurance_number]).to eq('INS-001') end

    it 'không bao gồm user info trực tiếp' do
      expect(result).not_to have_key(:email)
      expect(result).not_to have_key(:full_name)
    end
  end
end