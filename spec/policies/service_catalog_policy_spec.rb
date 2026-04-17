# frozen_string_literal: true

require 'rails_helper'

RSpec.describe ServiceCatalogPolicy, type: :policy do
  let(:clinic)      { create(:clinic) }
  let(:admin)       { create(:user, clinic:).tap { |u| u.add_role(:admin) } }
  let(:super_admin) { create(:user).tap { |u| u.add_role(:super_admin) } }
  let(:doctor)      { create(:user, clinic:).tap { |u| u.add_role(:doctor) } }
  let(:patient)     { create(:user).tap { |u| u.add_role(:patient) } }
  let(:service)     { create(:service_catalog, clinic:) }

  subject { described_class }

  describe '#index? / #show?' do
    it 'allows everyone including unauthenticated' do
      expect(subject.new(patient, service).index?).to be true
      expect(subject.new(doctor,  service).show?).to  be true
    end
  end

  describe '#create? / #update? / #destroy?' do
    it 'allows admin' do
      expect(subject.new(admin, service).create?).to  be true
      expect(subject.new(admin, service).update?).to  be true
      expect(subject.new(admin, service).destroy?).to be true
    end

    it 'allows super_admin' do
      expect(subject.new(super_admin, service).create?).to be true
    end

    it 'denies doctor' do
      expect(subject.new(doctor, service).create?).to  be false
      expect(subject.new(doctor, service).update?).to  be false
      expect(subject.new(doctor, service).destroy?).to be false
    end

    it 'denies patient' do
      expect(subject.new(patient, service).create?).to be false
    end
  end
end