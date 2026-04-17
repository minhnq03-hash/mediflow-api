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

  describe '#average_rating' do
    let(:clinic)         { create(:clinic) }
    let(:doctor_profile) { create(:doctor_profile, clinic:) }
  
    context 'khi không có rating' do
      it 'trả về 0.0' do
        expect(doctor_profile.average_rating).to eq(0.0)
      end
    end
  
    context 'khi có ratings' do
      let(:patient1) { create(:user) }
      let(:patient2) { create(:user) }
  
      before do
        appt1 = create(:appointment, :completed, doctor_profile:, patient: patient1, clinic:)
        appt2 = create(:appointment, :completed, doctor_profile:, patient: patient2, clinic:)
        create(:doctor_rating, appointment: appt1, rating: 4)
        create(:doctor_rating, appointment: appt2, rating: 5)
      end
  
      it 'tính đúng average' do
        expect(doctor_profile.average_rating).to eq(4.5)
      end
    end
  
    context 'khi rating bị hidden' do
      let(:patient) { create(:user) }
  
      before do
        appt = create(:appointment, :completed, doctor_profile:, patient:, clinic:)
        create(:doctor_rating, appointment: appt, rating: 1, status: :hidden)
      end
  
      it 'không tính hidden ratings' do
        expect(doctor_profile.average_rating).to eq(0.0)
      end
    end
  end
  
  describe '#total_ratings' do
    let(:clinic)         { create(:clinic) }
    let(:doctor_profile) { create(:doctor_profile, clinic:) }
  
    context 'khi không có rating' do
      it 'trả về 0' do
        expect(doctor_profile.total_ratings).to eq(0)
      end
    end
  
    context 'khi có published ratings' do
      before do
        2.times do
          patient = create(:user)
          appt = create(:appointment, :completed, doctor_profile:, patient:, clinic:)
          create(:doctor_rating, appointment: appt, rating: 5)
        end
      end
  
      it 'đếm đúng số ratings' do
        expect(doctor_profile.total_ratings).to eq(2)
      end
    end
  
    context 'khi có hidden ratings' do
      before do
        patient = create(:user)
        appt = create(:appointment, :completed, doctor_profile:, patient:, clinic:)
        create(:doctor_rating, appointment: appt, rating: 3, status: :hidden)
      end
  
      it 'không đếm hidden ratings' do
        expect(doctor_profile.total_ratings).to eq(0)
      end
    end
  end

  describe '#statistics' do
    let(:doctor_profile) do
      create(:doctor_profile,
        user: create(:user, :doctor, clinic: clinic),
        clinic: clinic,
        consultation_fee: 300_000
      )
    end

    context 'khi chưa có appointments' do
      it 'trả về toàn bộ giá trị mặc định' do
        stats = doctor_profile.statistics

        expect(stats[:total_patients]).to eq(0)
        expect(stats[:total_appointments]).to eq(0)
        expect(stats[:completed_count]).to eq(0)
        expect(stats[:cancelled_count]).to eq(0)
        expect(stats[:no_show_count]).to eq(0)
        expect(stats[:completion_rate]).to eq(0.0)
        expect(stats[:average_rating]).to eq(0.0)
        expect(stats[:total_ratings]).to eq(0)
        expect(stats[:total_revenue]).to eq(0)
      end
    end

    context 'khi có đủ các loại appointment status' do
      let(:patient1) { create(:user) }
      let(:patient2) { create(:user) }

      before do
        appt1 = create(:appointment, :completed,
          doctor_profile: doctor_profile,
          patient: patient1,
          clinic: clinic,
          scheduled_date: Date.current + 1.day,
          scheduled_time: '08:00'
        )

        appt2 = create(:appointment, :completed,
          doctor_profile: doctor_profile,
          patient: patient2,
          clinic: clinic,
          scheduled_date: Date.current + 1.day,
          scheduled_time: '08:30'
        )

        create(:appointment, :cancelled,
          doctor_profile: doctor_profile,
          patient: patient1,
          clinic: clinic,
          scheduled_date: Date.current + 1.day,
          scheduled_time: '09:00'
        )

        create(:appointment, :no_show,
          doctor_profile: doctor_profile,
          patient: patient2,
          clinic: clinic,
          scheduled_date: Date.current + 1.day,
          scheduled_time: '09:30'
        )

        create(:doctor_rating, appointment: appt1, rating: 4)
        create(:doctor_rating, appointment: appt2, rating: 5)
      end

      it 'tính đúng total_patients distinct' do
        expect(doctor_profile.statistics[:total_patients]).to eq(2)
      end

      it 'tính đúng total_appointments' do
        expect(doctor_profile.statistics[:total_appointments]).to eq(4)
      end

      it 'tính đúng completed_count' do
        expect(doctor_profile.statistics[:completed_count]).to eq(2)
      end

      it 'tính đúng cancelled_count' do
        expect(doctor_profile.statistics[:cancelled_count]).to eq(1)
      end

      it 'tính đúng no_show_count' do
        expect(doctor_profile.statistics[:no_show_count]).to eq(1)
      end

      it 'tính đúng completion_rate' do
        expect(doctor_profile.statistics[:completion_rate]).to eq(50.0)
      end

      it 'tính đúng average_rating' do
        expect(doctor_profile.statistics[:average_rating]).to eq(4.5)
      end

      it 'tính đúng total_ratings' do
        expect(doctor_profile.statistics[:total_ratings]).to eq(2)
      end

      it 'tính đúng total_revenue' do
        expect(doctor_profile.statistics[:total_revenue]).to eq(600_000)
      end
    end

    context 'khi nhiều completed appointments cùng 1 patient' do
      let(:patient) { create(:user) }

      before do
        %w[08:00 08:30 09:00].each do |time|
          appt = create(:appointment, :completed,
            doctor_profile: doctor_profile,
            patient: patient,
            clinic: clinic,
            scheduled_date: Date.current + 2.days,
            scheduled_time: time
          )
          create(:doctor_rating, appointment: appt, rating: 5)
        end
      end

      it 'đếm total_patients theo distinct patient_id' do
        expect(doctor_profile.statistics[:total_patients]).to eq(1)
      end

      it 'đếm total_appointments đúng' do
        expect(doctor_profile.statistics[:total_appointments]).to eq(3)
      end

      it 'tính total_revenue đúng' do
        expect(doctor_profile.statistics[:total_revenue]).to eq(900_000)
      end
    end

    context 'khi có hidden ratings' do
      let(:patient1) { create(:user) }
      let(:patient2) { create(:user) }

      before do
        appt1 = create(:appointment, :completed,
          doctor_profile: doctor_profile,
          patient: patient1,
          clinic: clinic,
          scheduled_date: Date.current + 3.days,
          scheduled_time: '10:00'
        )

        appt2 = create(:appointment, :completed,
          doctor_profile: doctor_profile,
          patient: patient2,
          clinic: clinic,
          scheduled_date: Date.current + 3.days,
          scheduled_time: '10:30'
        )

        create(:doctor_rating, appointment: appt1, rating: 5, status: :published)
        create(:doctor_rating, appointment: appt2, rating: 1, status: :hidden)
      end

      it 'không tính hidden ratings vào average_rating' do
        expect(doctor_profile.statistics[:average_rating]).to eq(5.0)
      end

      it 'không tính hidden ratings vào total_ratings' do
        expect(doctor_profile.statistics[:total_ratings]).to eq(1)
      end
    end

    context 'khi có nhiều data' do
      before do
        20.times do |i|
          patient = create(:user)
          create(:appointment, :completed,
            doctor_profile: doctor_profile,
            patient: patient,
            clinic: clinic,
            scheduled_date: Date.current + 4.days + (i / 8).days,
            scheduled_time: format('%02d:%02d', 8 + (i % 8), 0)
          )
        end

        5.times do |i|
          create(:appointment, :cancelled,
            doctor_profile: doctor_profile,
            patient: create(:user),
            clinic: clinic,
            scheduled_date: Date.current + 7.days + i.days,
            scheduled_time: '13:00'
          )
        end

        3.times do |i|
          create(:appointment, :no_show,
            doctor_profile: doctor_profile,
            patient: create(:user),
            clinic: clinic,
            scheduled_date: Date.current + 14.days + i.days,
            scheduled_time: '14:00'
          )
        end
      end

      it 'vẫn tính đúng với nhiều records' do
        stats = doctor_profile.statistics

        expect(stats[:completed_count]).to eq(20)
        expect(stats[:cancelled_count]).to eq(5)
        expect(stats[:no_show_count]).to eq(3)
        expect(stats[:total_appointments]).to eq(28)
        expect(stats[:total_patients]).to eq(20)
        expect(stats[:completion_rate]).to eq((20.0 / 28 * 100).round(1))
        expect(stats[:total_revenue]).to eq(20 * 300_000)
      end
    end
  end
end