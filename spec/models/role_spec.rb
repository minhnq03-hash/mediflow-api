# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Role, type: :model do
  # ─── Associations ──────────────────────────────
  describe 'associations' do
    it { is_expected.to have_and_belong_to_many(:users) }
    it { is_expected.to belong_to(:resource).optional }
  end

  # ─── Validations ───────────────────────────────
  describe 'validations' do
    it 'validates resource_type inclusion' do
      role = build(:role, resource_type: 'InvalidType')
      expect(role).not_to be_valid
    end

    it 'allows nil resource_type' do
      role = build(:role, resource_type: nil)
      expect(role).to be_valid
    end
  end

  # ─── Valid Roles ───────────────────────────────
  describe 'VALID_ROLES' do
    it 'User có đúng 6 roles hợp lệ' do
      expect(User::VALID_ROLES).to match_array(
        %w[super_admin admin doctor nurse receptionist patient]
      )
    end
  end
end