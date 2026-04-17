# frozen_string_literal: true

require 'rails_helper'

RSpec.describe LeaveRequestPolicy, type: :policy do
  let(:clinic)         { create(:clinic) }
  let(:doctor_user)    { create(:user, clinic:).tap { |u| u.add_role(:doctor) } }
  let(:admin)          { create(:user, clinic:).tap { |u| u.add_role(:admin) } }
  let(:super_admin)    { create(:user).tap { |u| u.add_role(:super_admin) } }
  let(:patient)        { create(:user).tap { |u| u.add_role(:patient) } }
  let(:doctor_profile) { create(:doctor_profile, user: doctor_user, clinic:) }
  let(:leave_request)  { create(:leave_request, doctor_profile:) }

  subject { described_class }

  describe '#index?' do
    it 'allows admin' do
      expect(subject.new(admin, leave_request).index?).to be true
    end
  
    it 'allows super_admin' do
      expect(subject.new(super_admin, leave_request).index?).to be true
    end
  
    # ✅ Cover admin_or_doctor? method
    it 'allows doctor' do
      expect(subject.new(doctor_user, leave_request).index?).to be true
    end
  
    it 'denies patient' do
      expect(subject.new(patient, leave_request).index?).to be false
    end
  end

  describe '#create?' do
    it 'allows doctor' do
      expect(subject.new(doctor_user, leave_request).create?).to be true
    end

    it 'denies patient' do
      expect(subject.new(patient, leave_request).create?).to be false
    end

    it 'denies admin' do
      expect(subject.new(admin, leave_request).create?).to be false
    end
  end

  describe '#approve?' do
    it 'allows admin' do
      expect(subject.new(admin, leave_request).approve?).to be true
    end

    it 'allows super_admin' do
      expect(subject.new(super_admin, leave_request).approve?).to be true
    end

    it 'denies doctor' do
      expect(subject.new(doctor_user, leave_request).approve?).to be false
    end
  end

  describe '#reject?' do
    it 'allows admin' do
      expect(subject.new(admin, leave_request).reject?).to be true
    end

    it 'denies doctor' do
      expect(subject.new(doctor_user, leave_request).reject?).to be false
    end
  end

  describe '#show?' do
    it 'allows owner doctor' do
      expect(subject.new(doctor_user, leave_request).show?).to be true
    end

    it 'allows admin' do
      expect(subject.new(admin, leave_request).show?).to be true
    end

    it 'denies other doctor' do
      other_doctor = create(:user).tap { |u| u.add_role(:doctor) }
      expect(subject.new(other_doctor, leave_request).show?).to be false
    end
  end
end