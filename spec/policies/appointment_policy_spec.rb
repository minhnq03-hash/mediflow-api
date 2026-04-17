# frozen_string_literal: true

require 'rails_helper'

RSpec.describe AppointmentPolicy, type: :policy do
  let(:clinic)         { create(:clinic) }
  let(:doctor_profile) { create(:doctor_profile, clinic:) }

  # Actors
  let(:super_admin)  { create(:user, :super_admin).tap  { |u| u.remove_role(:patient) } }
  let(:admin)        { create(:user, :admin,        clinic:).tap { |u| u.remove_role(:patient) } }
  let(:doctor)       { create(:user, :doctor,       clinic:).tap { |u| u.remove_role(:patient) } }
  let(:nurse)        { create(:user, :nurse,        clinic:).tap { |u| u.remove_role(:patient) } }
  let(:receptionist) { create(:user, :receptionist, clinic:).tap { |u| u.remove_role(:patient) } }
  let(:patient)      { create(:user, :patient) }
  let(:other_patient){ create(:user, :patient) }

  let(:appointment) do
    create(:appointment, clinic:, doctor_profile:, patient:)
  end

  subject { described_class }

  # ─── index? ──────────────────────────────────────────────────────
  describe '#index?' do
    it 'allows super_admin'  do
      expect(subject.new(super_admin,  appointment).index?).to be true
    end
    it 'allows admin'        do
      expect(subject.new(admin,        appointment).index?).to be true
    end
    it 'allows doctor'       do
      expect(subject.new(doctor,       appointment).index?).to be true
    end
    it 'allows nurse'        do
      expect(subject.new(nurse,        appointment).index?).to be true
    end
    it 'allows receptionist' do
      expect(subject.new(receptionist, appointment).index?).to be true
    end
    it 'allows patient'      do
      expect(subject.new(patient,      appointment).index?).to be true
    end
  end

  # ─── show? ───────────────────────────────────────────────────────
  describe '#show?' do
    it 'allows owner patient' do
      expect(subject.new(patient, appointment).show?).to be true
    end

    it 'denies other patient' do
      expect(subject.new(other_patient, appointment).show?).to be false
    end

    it 'allows staff' do
      expect(subject.new(receptionist, appointment).show?).to be true
    end
  end

  # ─── create? ─────────────────────────────────────────────────────
  describe '#create?' do
    it 'allows patient' do
      expect(subject.new(patient, appointment).create?).to be true
    end

    it 'denies doctor' do
      expect(doctor.has_role?(:patient)).to be false  # debug line
      expect(subject.new(doctor, appointment).create?).to be false
    end

    it 'denies admin' do
      expect(subject.new(admin, appointment).create?).to be false
    end
  end

  # ─── create_walkin? ──────────────────────────────────────────────
  describe '#create_walkin?' do
    it 'allows receptionist' do
      expect(subject.new(receptionist, appointment).create_walkin?).to be true
    end

    it 'allows admin' do
      expect(subject.new(admin, appointment).create_walkin?).to be true
    end

    it 'denies patient' do
      expect(subject.new(patient, appointment).create_walkin?).to be false
    end

    it 'denies doctor' do
      expect(subject.new(doctor, appointment).create_walkin?).to be false
    end
  end

  # ─── confirm? ────────────────────────────────────────────────────
  describe '#confirm?' do
    it 'allows receptionist' do
      expect(subject.new(receptionist, appointment).confirm?).to be true
    end

    it 'allows admin' do
      expect(subject.new(admin, appointment).confirm?).to be true
    end

    it 'denies patient' do
      expect(subject.new(patient, appointment).confirm?).to be false
    end
  end

  # ─── cancel? ─────────────────────────────────────────────────────
  describe '#cancel?' do
    it 'allows owner patient' do
      expect(subject.new(patient, appointment).cancel?).to be true
    end

    it 'denies other patient' do
      expect(subject.new(other_patient, appointment).cancel?).to be false
    end

    it 'allows staff' do
      expect(subject.new(receptionist, appointment).cancel?).to be true
    end
  end

  # ─── checkin? ────────────────────────────────────────────────────
  describe '#checkin?' do
    it 'allows receptionist' do
      expect(subject.new(receptionist, appointment).checkin?).to be true
    end

    it 'denies patient' do
      expect(subject.new(patient, appointment).checkin?).to be false
    end
  end

  # ─── Scope ───────────────────────────────────────────────────────
  describe 'Scope' do
    let!(:clinic_appointment)  { create(:appointment, clinic:) }
    let!(:other_appointment)   { create(:appointment) }
    let!(:patient_appointment) { create(:appointment, patient:) }
    let!(:doctor_appointment)  { create(:appointment, doctor_profile:) }

    def resolve(user)
      described_class::Scope.new(user, Appointment).resolve
    end

    it 'super_admin thấy tất cả' do
      expect(resolve(super_admin)).to include(clinic_appointment, other_appointment)
    end

    it 'admin thấy appointments trong clinic' do
      result = resolve(admin)
      expect(result).to     include(clinic_appointment)
      expect(result).not_to include(other_appointment)
    end

    it 'doctor thấy appointments của mình' do
      allow(doctor).to receive(:doctor_profile).and_return(doctor_profile)
      result = resolve(doctor)
      expect(result).to     include(doctor_appointment)
      expect(result).not_to include(other_appointment)
    end

    it 'patient thấy appointments của mình' do
      result = resolve(patient)
      expect(result).to     include(patient_appointment)
      expect(result).not_to include(other_appointment)
    end
  end
end