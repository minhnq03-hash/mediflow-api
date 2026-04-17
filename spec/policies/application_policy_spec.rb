# frozen_string_literal: true

require 'rails_helper'

RSpec.describe ApplicationPolicy do
  let(:user)   { create(:user) }
  let(:record) { create(:clinic) }
  let(:policy) { described_class.new(user, record) }

  describe 'initialize' do
    it 'raise lỗi khi user nil' do
      expect {
        described_class.new(nil, record)
      }.to raise_error(Pundit::NotAuthorizedError, 'must be logged in')
    end

    it 'không raise lỗi khi có user' do
      expect { policy }.not_to raise_error
    end
  end

  describe 'default permissions - tất cả đều false' do
    it { expect(policy.index?).to   be false }
    it { expect(policy.show?).to    be false }
    it { expect(policy.create?).to  be false }
    it { expect(policy.new?).to     be false }
    it { expect(policy.update?).to  be false }
    it { expect(policy.edit?).to    be false }
    it { expect(policy.destroy?).to be false }
    it { expect(policy.manage?).to  be false }
  end

  describe '#super_admin?' do
    context 'khi user là super_admin' do
      let(:user) { create(:user, :super_admin) }
      it { expect(policy.super_admin?).to be true }
    end

    context 'khi user không phải super_admin' do
      let(:user) { create(:user, :admin) }
      it { expect(policy.super_admin?).to be false }
    end
  end

  describe '#admin_or_above?' do
    context 'khi user là super_admin' do
      let(:user) { create(:user, :super_admin) }
      it { expect(policy.admin_or_above?).to be true }
    end

    context 'khi user là admin' do
      let(:user) { create(:user, :admin) }
      it { expect(policy.admin_or_above?).to be true }
    end

    context 'khi user là doctor' do
      let(:user) { create(:user, :doctor) }
      it { expect(policy.admin_or_above?).to be false }
    end

    context 'khi user là patient' do
      let(:user) { create(:user) }
      it { expect(policy.admin_or_above?).to be false }
    end
  end
end