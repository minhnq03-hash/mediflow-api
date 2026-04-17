# frozen_string_literal: true

require 'rails_helper'

RSpec.describe UserPolicy do
  let(:clinic)      { create(:clinic) }
  let(:super_admin) { create(:user, :super_admin) }
  let(:admin)       { create(:user, :admin, clinic: clinic) }
  let(:doctor)      { create(:user, :doctor, clinic: clinic) }
  let(:patient)     { create(:user) }

  subject { described_class }

  # ─── index? ────────────────────────────────────
  describe '#index?' do
    it 'super_admin có thể xem list' do
      expect(subject.new(super_admin, patient).index?).to be true
    end

    it 'admin có thể xem list' do
      expect(subject.new(admin, patient).index?).to be true
    end

    it 'doctor không thể xem list' do
      expect(subject.new(doctor, patient).index?).to be false
    end

    it 'patient không thể xem list' do
      expect(subject.new(patient, doctor).index?).to be false
    end
  end

  # ─── show? ─────────────────────────────────────
  describe '#show?' do
    it 'admin có thể xem bất kỳ user' do
      expect(subject.new(admin, patient).show?).to be true
    end

    it 'user có thể xem chính mình' do
      expect(subject.new(patient, patient).show?).to be true
    end

    it 'user không thể xem người khác' do
      other = create(:user)
      expect(subject.new(patient, other).show?).to be false
    end
  end

  # ─── update? ───────────────────────────────────
  describe '#update?' do
    it 'admin có thể update bất kỳ user' do
      expect(subject.new(admin, patient).update?).to be true
    end

    it 'user có thể update chính mình' do
      expect(subject.new(patient, patient).update?).to be true
    end

    it 'user không thể update người khác' do
      other = create(:user)
      expect(subject.new(patient, other).update?).to be false
    end
  end

  # ─── destroy? ──────────────────────────────────
  describe '#destroy?' do
    it 'super_admin có thể xóa' do
      expect(subject.new(super_admin, patient).destroy?).to be true
    end

    it 'admin có thể xóa' do
      expect(subject.new(admin, patient).destroy?).to be true
    end

    it 'patient không thể xóa' do
      expect(subject.new(patient, doctor).destroy?).to be false
    end
  end

  # ─── manage? ───────────────────────────────────
  describe '#manage?' do
    it 'admin có thể manage' do
      expect(subject.new(admin, patient).manage?).to be true
    end

    it 'patient không thể manage' do
      expect(subject.new(patient, doctor).manage?).to be false
    end
  end

  # ─── Scope ─────────────────────────────────────
  describe 'Scope' do
    let!(:clinic_user)  { create(:user, :doctor, clinic: clinic) }
    let!(:other_clinic) { create(:clinic) }
    let!(:other_user)   { create(:user, :doctor, clinic: other_clinic) }

    context 'super_admin' do
      it 'thấy tất cả users' do
        scope = described_class::Scope.new(super_admin, User).resolve
        expect(scope).to include(clinic_user, other_user)
      end
    end

    context 'admin' do
      it 'chỉ thấy users trong clinic của mình' do
        scope = described_class::Scope.new(admin, User).resolve
        expect(scope).to     include(clinic_user)
        expect(scope).not_to include(other_user)
      end
    end

    context 'patient' do
      it 'chỉ thấy chính mình' do
        scope = described_class::Scope.new(patient, User).resolve
        expect(scope).to     include(patient)
        expect(scope).not_to include(clinic_user)
      end
    end
  end
end