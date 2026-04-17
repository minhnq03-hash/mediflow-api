# frozen_string_literal: true

require 'rails_helper'

RSpec.describe DoctorRatingPolicy, type: :policy do
  let(:clinic)         { create(:clinic) }
  let(:doctor_profile) { create(:doctor_profile, clinic:) }
  let(:patient)        { create(:user, :patient) }
  let(:admin)          { create(:user, :admin, clinic:).tap { |u| u.remove_role(:patient) } }
  let(:doctor_user)    { create(:user, :doctor, clinic:).tap { |u| u.remove_role(:patient) } }
  let(:rating)         { build_stubbed(:doctor_rating) }

  subject { described_class }

  describe '#index? / #show?' do
    it 'allows everyone' do
      [patient, admin, doctor_user].each do |user|
        expect(subject.new(user, rating).index?).to be true
        expect(subject.new(user, rating).show?).to  be true
      end
    end
  end

  describe '#create?' do
    it 'allows patient' do
      expect(subject.new(patient, rating).create?).to be true
    end

    it 'denies admin' do
      expect(subject.new(admin, rating).create?).to be false
    end

    it 'denies doctor' do
      expect(subject.new(doctor_user, rating).create?).to be false
    end
  end

  describe '#destroy?' do
    it 'allows admin' do
      expect(subject.new(admin, rating).destroy?).to be true
    end

    it 'denies patient' do
      expect(subject.new(patient, rating).destroy?).to be false
    end
  end
end