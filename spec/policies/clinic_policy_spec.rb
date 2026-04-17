# frozen_string_literal: true

require 'rails_helper'

RSpec.describe ClinicPolicy do
  let(:clinic)      { create(:clinic) }
  let(:super_admin) { create(:user, :super_admin) }
  let(:admin)       { create(:user, :admin, clinic: clinic) }
  let(:doctor)      { create(:user, :doctor, clinic: clinic) }
  let(:patient)     { create(:user) }

  subject { described_class }

  # ─── index? ────────────────────────────────────
  describe '#index?' do
    it { expect(subject.new(super_admin, clinic).index?).to be true }
    it { expect(subject.new(admin,       clinic).index?).to be true }
    it { expect(subject.new(doctor,      clinic).index?).to be true }
    it { expect(subject.new(patient,     clinic).index?).to be true }
  end

  # ─── show? ─────────────────────────────────────
  describe '#show?' do
    it { expect(subject.new(super_admin, clinic).show?).to be true }
    it { expect(subject.new(admin,       clinic).show?).to be true }
    it { expect(subject.new(patient,     clinic).show?).to be true }
  end

  # ─── create? ───────────────────────────────────
  describe '#create?' do
    it 'super_admin có thể tạo' do
      expect(subject.new(super_admin, clinic).create?).to be true
    end

    it 'admin không thể tạo' do
      expect(subject.new(admin, clinic).create?).to be false
    end

    it 'doctor không thể tạo' do
      expect(subject.new(doctor, clinic).create?).to be false
    end
  end

  # ─── update? ───────────────────────────────────
  describe '#update?' do
    it 'super_admin có thể update bất kỳ clinic' do
      other_clinic = create(:clinic)
      expect(subject.new(super_admin, other_clinic).update?).to be true
    end

    it 'admin có thể update clinic của mình' do
      expect(subject.new(admin, clinic).update?).to be true
    end

    it 'admin không thể update clinic khác' do
      other_clinic = create(:clinic)
      expect(subject.new(admin, other_clinic).update?).to be false
    end

    it 'doctor không thể update' do
      expect(subject.new(doctor, clinic).update?).to be false
    end
  end

  # ─── destroy? ──────────────────────────────────
  describe '#destroy?' do
    it 'super_admin có thể xóa' do
      expect(subject.new(super_admin, clinic).destroy?).to be true
    end

    it 'admin không thể xóa' do
      expect(subject.new(admin, clinic).destroy?).to be false
    end
  end

  # ─── Scope ─────────────────────────────────────
  describe 'Scope' do
    let!(:clinic1) { create(:clinic, status: :active) }
    let!(:clinic2) { create(:clinic, status: :active) }

    context 'super_admin' do
      it 'thấy tất cả clinics' do
        scope = described_class::Scope.new(super_admin, Clinic).resolve
        expect(scope).to include(clinic1, clinic2)
      end
    end

    context 'admin của clinic1' do
      let(:admin_user) { create(:user, :admin, clinic: clinic1) }

      it 'chỉ thấy clinic của mình' do
        scope = described_class::Scope.new(admin_user, Clinic).resolve
        expect(scope).to     include(clinic1)
        expect(scope).not_to include(clinic2)
      end
    end

    context 'patient' do
      it 'chỉ thấy clinic active' do
        inactive_clinic = create(:clinic, status: :inactive)
        scope = described_class::Scope.new(patient, Clinic).resolve
        expect(scope).to     include(clinic1, clinic2)
        expect(scope).not_to include(inactive_clinic)
      end
    end
  end
end