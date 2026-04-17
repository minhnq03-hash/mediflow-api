# frozen_string_literal: true

require 'rails_helper'

RSpec.describe ClinicSerializer do
  let(:clinic) { create(:clinic, name: 'Test Clinic', city: 'HCM') }

  # ─── Default View ──────────────────────────────
  describe 'default view' do
    subject(:result) { described_class.render_as_hash(clinic) }

    it 'bao gồm id' do
      expect(result[:id]).to eq(clinic.id)
    end

    it 'bao gồm name' do
      expect(result[:name]).to eq('Test Clinic')
    end

    it 'bao gồm slug' do
      expect(result[:slug]).to eq(clinic.slug)
    end

    it 'bao gồm status' do
      expect(result[:status]).to eq(clinic.status)
    end

    it 'bao gồm city' do
      expect(result[:city]).to eq('HCM')
    end

    it 'logo_url nil khi không có logo' do
      expect(result[:logo_url]).to be_nil
    end

    it 'logo_url có giá trị khi có logo' do
      clinic.update!(logo: 'https://example.com/logo.png')
      result = described_class.render_as_hash(clinic)
      expect(result[:logo_url]).to eq('https://example.com/logo.png')
    end

    it 'không bao gồm settings trong default view' do
      expect(result).not_to have_key(:settings)
    end

    it 'không bao gồm departments_count trong default view' do
      expect(result).not_to have_key(:departments_count)
    end
  end

  # ─── Detailed View ─────────────────────────────
  describe 'detailed view' do
    let!(:department) { create(:department, clinic: clinic) }
    subject(:result)  { described_class.render_as_hash(clinic, view: :detailed) }

    it 'bao gồm settings' do
      expect(result).to have_key(:settings)
    end

    it 'bao gồm departments_count đúng' do
      expect(result[:departments_count]).to eq(1)
    end

    it 'bao gồm doctors_count' do
      expect(result).to have_key(:doctors_count)
    end

    it 'bao gồm departments array' do
      expect(result[:departments]).to be_an(Array)
      expect(result[:departments].first[:name]).to eq(department.name)
    end

    it 'departments_count không đếm deleted departments' do
      department.soft_delete!
      result = described_class.render_as_hash(clinic, view: :detailed)
      expect(result[:departments_count]).to eq(0)
    end
  end

  # ─── Collection ────────────────────────────────
  describe 'render collection' do
    let!(:clinic2) { create(:clinic) }

    it 'render array of clinics' do
      result = described_class.render_as_hash([clinic, clinic2])
      expect(result).to be_an(Array)
      expect(result.length).to eq(2)
    end
  end
end