# frozen_string_literal: true

require 'rails_helper'

RSpec.describe DepartmentSerializer do
  let(:clinic)     { create(:clinic) }
  let(:department) { create(:department, clinic: clinic, name: 'Cardiology', code: 'CARD') }

  # ─── Default View ──────────────────────────────
  describe 'default view' do
    subject(:result) { described_class.render_as_hash(department) }

    it 'bao gồm id'        do expect(result[:id]).to eq(department.id) end
    it 'bao gồm name'      do expect(result[:name]).to eq('Cardiology') end
    it 'bao gồm code'      do expect(result[:code]).to eq('CARD') end
    it 'bao gồm status'    do expect(result[:status]).to eq(department.status) end
    it 'bao gồm clinic_id' do expect(result[:clinic_id]).to eq(clinic.id) end

    it 'không bao gồm doctors_count trong default view' do
      expect(result).not_to have_key(:doctors_count)
    end
  end

  # ─── Detailed View ─────────────────────────────
  describe 'detailed view' do
    subject(:result) { described_class.render_as_hash(department, view: :detailed) }

    it 'bao gồm doctors_count' do
      expect(result[:doctors_count]).to eq(0)
    end

    it 'đếm đúng số doctor active' do
      user1 = create(:user, :doctor, clinic: clinic)
      user2 = create(:user, :doctor, clinic: clinic)
      create(:doctor_profile, user: user1, clinic: clinic,
             department: department, status: :active)
      create(:doctor_profile, user: user2, clinic: clinic,
             department: department, status: :inactive)

      result = described_class.render_as_hash(department, view: :detailed)
      expect(result[:doctors_count]).to eq(1)
    end
  end
end