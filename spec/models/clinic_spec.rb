# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Clinic, type: :model do
  subject(:clinic) { build(:clinic) }

  describe 'associations' do
    it { should have_many(:users) }
    it { should have_many(:departments).dependent(:destroy) }
    it { should have_many(:doctor_profiles).dependent(:destroy) }
  end

  describe 'validations' do
    it { should validate_presence_of(:name) }
    it { should validate_uniqueness_of(:slug) }
  end

  describe 'callbacks' do
    describe '#generate_slug' do
      it 'auto generates slug from name' do
        clinic = create(:clinic, name: 'My Clinic')
        expect(clinic.slug).to be_present
        expect(clinic.slug).to match(/\A[a-z0-9-]+\z/)
      end

      it 'generates unique slug on conflict' do
        create(:clinic, name: 'Same Name', slug: 'same-name')
        clinic2 = create(:clinic, name: 'Same Name')
        expect(clinic2.slug).not_to eq('same-name')
      end
    end
  end

  describe '#full_address' do
    it 'combines address and city' do
      clinic.address = '123 Main St'
      clinic.city = 'HCM'
      expect(clinic.full_address).to eq('123 Main St, HCM')
    end
  end
end