# frozen_string_literal: true

require 'rails_helper'

RSpec.describe PatientProfile, type: :model do
  let(:user) { create(:user, :patient) }
  subject { build(:patient_profile, user: user) }

  # ─── Associations ──────────────────────────────
  describe 'associations' do
    it { is_expected.to belong_to(:user) }
  end

  # ─── Validations ───────────────────────────────
  describe 'validations' do
    describe 'blood_type' do
      %w[A+ A- B+ B- AB+ AB- O+ O-].each do |valid_type|
        it "valid với blood type #{valid_type}" do
          expect(build(:patient_profile, user: user, blood_type: valid_type)).to be_valid
        end
      end

      it 'invalid với blood type không hợp lệ' do
        p = build(:patient_profile, user: user, blood_type: 'INVALID')
        expect(p).not_to be_valid
        expect(p.errors[:blood_type]).to be_present
      end

      it 'valid khi blood_type blank' do
        expect(build(:patient_profile, user: user, blood_type: '')).to be_valid
      end

      it 'valid khi blood_type nil' do
        expect(build(:patient_profile, user: user, blood_type: nil)).to be_valid
      end
    end
  end

  # ─── Delegations ───────────────────────────────
  describe 'delegations' do
    let(:saved_profile) { create(:patient_profile, user: user) }

    it 'delegates full_name to user' do
      expect(saved_profile.full_name).to eq(user.full_name)
    end

    it 'delegates email to user' do
      expect(saved_profile.email).to eq(user.email)
    end

    it 'delegates phone to user' do
      expect(saved_profile.phone).to eq(user.phone)
    end

    it 'delegates date_of_birth to user' do
      expect(saved_profile.date_of_birth).to eq(user.date_of_birth)
    end
  end
end