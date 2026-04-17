# frozen_string_literal: true

require 'rails_helper'

RSpec.describe DoctorProfilePolicy, type: :policy do
  let(:clinic)         { create(:clinic) }
  let(:super_admin)    { create(:user, :super_admin).tap { |u| u.remove_role(:patient) } }
  let(:admin)          { create(:user, :admin, clinic:).tap { |u| u.remove_role(:patient) } }
  let(:doctor_user)    { create(:user, :doctor, clinic:).tap { |u| u.remove_role(:patient) } }
  let(:nurse)          { create(:user, :nurse, clinic:).tap { |u| u.remove_role(:patient) } }
  let(:receptionist)   { create(:user, :receptionist, clinic:).tap { |u| u.remove_role(:patient) } }
  let(:patient)        { create(:user, :patient) }

  let(:doctor_profile) { create(:doctor_profile, user: doctor_user, clinic:) }

  subject { described_class }

  # ─── index? ──────────────────────────────────────────────────────
  describe '#index?' do
    it 'allows super_admin'  do expect(subject.new(super_admin,  DoctorProfile).index?).to be true end
    it 'allows admin'        do expect(subject.new(admin,        DoctorProfile).index?).to be true end
    it 'allows doctor'       do expect(subject.new(doctor_user,  DoctorProfile).index?).to be true end
    it 'allows nurse'        do expect(subject.new(nurse,        DoctorProfile).index?).to be true end
    it 'allows receptionist' do expect(subject.new(receptionist, DoctorProfile).index?).to be true end
    it 'allows patient'      do expect(subject.new(patient,      DoctorProfile).index?).to be true end
  end

  # ─── show? ───────────────────────────────────────────────────────
  describe '#show?' do
    it 'allows everyone' do
      [super_admin, admin, doctor_user, nurse, receptionist, patient].each do |user|
        expect(subject.new(user, doctor_profile).show?).to be true
      end
    end
  end

  # ─── create? ─────────────────────────────────────────────────────
  describe '#create?' do
    it 'allows admin' do
      expect(subject.new(admin, DoctorProfile).create?).to be true
    end

    it 'allows super_admin' do
      expect(subject.new(super_admin, DoctorProfile).create?).to be true
    end

    it 'denies doctor' do
      expect(subject.new(doctor_user, DoctorProfile).create?).to be false
    end

    it 'denies patient' do
      expect(subject.new(patient, DoctorProfile).create?).to be false
    end

    it 'denies nurse' do
      expect(subject.new(nurse, DoctorProfile).create?).to be false
    end
  end

  # ─── update? ─────────────────────────────────────────────────────
  describe '#update?' do
    it 'allows admin' do
      expect(subject.new(admin, doctor_profile).update?).to be true
    end

    it 'allows super_admin' do
      expect(subject.new(super_admin, doctor_profile).update?).to be true
    end

    it 'allows owner doctor (chính mình)' do
      expect(subject.new(doctor_user, doctor_profile).update?).to be true
    end

    it 'denies other doctor' do
      other_doctor = create(:user, :doctor, clinic:).tap { |u| u.remove_role(:patient) }
      expect(subject.new(other_doctor, doctor_profile).update?).to be false
    end

    it 'denies patient' do
      expect(subject.new(patient, doctor_profile).update?).to be false
    end
  end

  # ─── Scope ───────────────────────────────────────────────────────
  describe 'Scope' do
    let(:other_clinic)       { create(:clinic) }
    let(:other_doctor_user)  { create(:user, :doctor, clinic: other_clinic).tap { |u| u.remove_role(:patient) } }
    let!(:active_profile)    { create(:doctor_profile, user: doctor_user,       clinic:,       status: :active) }
    let!(:inactive_profile)  { create(:doctor_profile, user: create(:user, :doctor, clinic:).tap { |u| u.remove_role(:patient) },
                                      clinic:, status: :inactive) }
    let!(:other_profile)     { create(:doctor_profile, user: other_doctor_user, clinic: other_clinic) }

    def resolve(user)
      described_class::Scope.new(user, DoctorProfile).resolve
    end

    it 'super_admin thấy tất cả' do
      expect(resolve(super_admin)).to include(active_profile, inactive_profile, other_profile)
    end

    it 'admin thấy tất cả trong clinic kể cả inactive' do
      result = resolve(admin)
      expect(result).to     include(active_profile, inactive_profile)
      expect(result).not_to include(other_profile)
    end

    it 'patient chỉ thấy active doctors (tất cả clinics)' do
      result = resolve(patient)
      expect(result).to     include(active_profile)
      expect(result).not_to include(inactive_profile)
      # patient thấy được doctors từ clinic khác (để chọn khi đặt lịch)
      expect(result).to     include(other_profile)
    end

    it 'doctor chỉ thấy active doctors trong clinic' do
      result = resolve(doctor_user)
      expect(result).to     include(active_profile)
      expect(result).not_to include(inactive_profile)
      expect(result).not_to include(other_profile)
    end

    it 'receptionist chỉ thấy active trong clinic' do
      result = resolve(receptionist)
      expect(result).to     include(active_profile)
      expect(result).not_to include(inactive_profile)
      expect(result).not_to include(other_profile)
    end
  end
end