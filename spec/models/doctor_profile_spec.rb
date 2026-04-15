# frozen_string_literal: true

require 'rails_helper'

RSpec.describe DoctorProfile, type: :model do
  let(:clinic)     { create(:clinic) }
  let(:department) { create(:department, clinic: clinic) }
  let(:user)       { create(:user, :doctor, clinic: clinic) }

  subject(:doctor_profile) do
    build(:doctor_profile, user: user, clinic: clinic, department: department)
  end

  # ─── Associations ──────────────────────────────
  describe 'associations' do
    it { should belong_to(:user) }
    it { should belong_to(:clinic) }
    it { should belong_to(:department).optional }
  end

  # ─── Validations ───────────────────────────────
  describe 'validations' do
    it { should validate_presence_of(:specialization) }

    describe 'license_number uniqueness' do
      it 'validates uniqueness' do
        create(:doctor_profile,
          user:           create(:user, :doctor, clinic: clinic),
          clinic:         clinic,
          license_number: 'VN-001'
        )
        dup = build(:doctor_profile,
          user:           user,
          clinic:         clinic,
          license_number: 'VN-001'
        )
        expect(dup).not_to be_valid
        expect(dup.errors[:license_number]).to be_present
      end

      it 'allows blank license_number' do
        profile = build(:doctor_profile,
          user:           user,
          clinic:         clinic,
          license_number: ''
        )
        expect(profile).to be_valid
      end
    end

    describe 'consultation_fee' do
      it 'is invalid when negative' do
        profile = build(:doctor_profile,
          user:             user,
          clinic:           clinic,
          consultation_fee: -1
        )
        expect(profile).not_to be_valid
        expect(profile.errors[:consultation_fee]).to be_present
      end

      it 'is valid when zero' do
        profile = build(:doctor_profile,
          user:             user,
          clinic:           clinic,
          consultation_fee: 0
        )
        expect(profile).to be_valid
      end

      it 'is valid when positive' do
        profile = build(:doctor_profile,
          user:             user,
          clinic:           clinic,
          consultation_fee: 300_000
        )
        expect(profile).to be_valid
      end
    end

    describe 'years_of_experience' do
      it 'is invalid when negative' do
        profile = build(:doctor_profile,
          user:                user,
          clinic:              clinic,
          years_of_experience: -1
        )
        expect(profile).not_to be_valid
      end

      it 'is valid when zero' do
        profile = build(:doctor_profile,
          user:                user,
          clinic:              clinic,
          years_of_experience: 0
        )
        expect(profile).to be_valid
      end
    end
  end

  # ─── Enums ─────────────────────────────────────
  describe 'enums' do
    it do
      should define_enum_for(:status).with_values(
        active: 0, inactive: 1, on_leave: 2
      ).with_prefix(:status) 
    end
  end

  # ─── Scopes ────────────────────────────────────
  describe 'scopes' do
    describe '.active_doctors' do
      it 'returns only active doctor profiles' do
        active   = create(:doctor_profile,
          user:    create(:user, :doctor, clinic: clinic),
          clinic:  clinic,
          status:  :active
        )
        inactive = create(:doctor_profile,
          user:    create(:user, :doctor, clinic: clinic),
          clinic:  clinic,
          status:  :inactive
        )
        expect(DoctorProfile.active_doctors).to include(active)
        expect(DoctorProfile.active_doctors).not_to include(inactive)
      end
    end

    describe '.by_specialization' do
      it 'filters by specialization' do
        cardio  = create(:doctor_profile,
          user:           create(:user, :doctor, clinic: clinic),
          clinic:         clinic,
          specialization: 'Cardiology'
        )
        internal = create(:doctor_profile,
          user:           create(:user, :doctor, clinic: clinic),
          clinic:         clinic,
          specialization: 'Internal Medicine'
        )
        result = DoctorProfile.by_specialization('Cardiology')
        expect(result).to include(cardio)
        expect(result).not_to include(internal)
      end
    end

    describe '.ordered' do
      it 'orders by user last_name' do
        user_z = create(:user, :doctor, last_name: 'Zzz', clinic: clinic)
        user_a = create(:user, :doctor, last_name: 'Aaa', clinic: clinic)
        prof_z = create(:doctor_profile, user: user_z, clinic: clinic)
        prof_a = create(:doctor_profile, user: user_a, clinic: clinic)

        result = DoctorProfile.ordered
        expect(result.first).to eq(prof_a)
        expect(result.last).to eq(prof_z)
      end
    end
  end

  # ─── Delegations ───────────────────────────────
  describe 'delegations' do
    let(:profile) { create(:doctor_profile, user: user, clinic: clinic) }

    it 'delegates full_name to user' do
      expect(profile.full_name).to eq(user.full_name)
    end

    it 'delegates email to user' do
      expect(profile.email).to eq(user.email)
    end

    it 'delegates phone to user' do
      expect(profile.phone).to eq(user.phone)
    end
  end
 
  # ─── Search ────────────────────────────────────
  describe '.search_doctors' do
    it 'finds by specialization' do
      profile = create(:doctor_profile,
        user:           create(:user, :doctor, clinic: clinic),
        clinic:         clinic,
        specialization: 'Cardiology'
      )
      result = DoctorProfile.search_doctors('Cardiology')
      expect(result).to include(profile)
    end

    it 'finds by user first_name' do
      doctor_user = create(:user, :doctor,
        first_name: 'Nguyen',
        last_name:  'Van A',
        clinic:     clinic
      )
      profile = create(:doctor_profile, user: doctor_user, clinic: clinic)
      result  = DoctorProfile.search_doctors('Nguyen')
      expect(result).to include(profile)
    end
  end
end