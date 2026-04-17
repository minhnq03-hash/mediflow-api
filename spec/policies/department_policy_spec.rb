# frozen_string_literal: true

require 'rails_helper'

RSpec.describe DepartmentPolicy do
  let(:clinic)      { create(:clinic) }
  let(:department)  { create(:department, clinic: clinic) }
  let(:super_admin) { create(:user, :super_admin) }
  let(:admin)       { create(:user, :admin, clinic: clinic) }
  let(:doctor)      { create(:user, :doctor, clinic: clinic) }
  let(:patient)     { create(:user) }

  subject { described_class }

  describe '#index?' do
    it { expect(subject.new(super_admin, department).index?).to be true }
    it { expect(subject.new(admin,       department).index?).to be true }
    it { expect(subject.new(doctor,      department).index?).to be true }
    it { expect(subject.new(patient,     department).index?).to be true }
  end

  describe '#show?' do
    it { expect(subject.new(super_admin, department).show?).to be true }
    it { expect(subject.new(doctor,      department).show?).to be true }
  end

  describe '#create?' do
    it 'super_admin có thể tạo' do
      expect(subject.new(super_admin, department).create?).to be true
    end

    it 'admin có thể tạo' do
      expect(subject.new(admin, department).create?).to be true
    end

    it 'doctor không thể tạo' do
      expect(subject.new(doctor, department).create?).to be false
    end

    it 'patient không thể tạo' do
      expect(subject.new(patient, department).create?).to be false
    end
  end

  describe '#update?' do
    it 'admin có thể update' do
      expect(subject.new(admin, department).update?).to be true
    end

    it 'doctor không thể update' do
      expect(subject.new(doctor, department).update?).to be false
    end
  end

  describe '#destroy?' do
    it 'admin có thể xóa' do
      expect(subject.new(admin, department).destroy?).to be true
    end

    it 'doctor không thể xóa' do
      expect(subject.new(doctor, department).destroy?).to be false
    end
  end

  describe 'Scope' do
    let!(:dept1)       { create(:department, clinic: clinic) }
    let!(:other_clinic) { create(:clinic) }
    let!(:dept2)       { create(:department, clinic: other_clinic) }

    context 'super_admin' do
      it 'thấy tất cả departments' do
        scope = described_class::Scope.new(super_admin, Department).resolve
        expect(scope).to include(dept1, dept2)
      end
    end

    context 'admin' do
      it 'chỉ thấy departments trong clinic của mình' do
        scope = described_class::Scope.new(admin, Department).resolve
        expect(scope).to     include(dept1)
        expect(scope).not_to include(dept2)
      end
    end
  end
end