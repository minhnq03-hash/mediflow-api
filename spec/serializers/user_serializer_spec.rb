# frozen_string_literal: true

require 'rails_helper'

RSpec.describe UserSerializer do
  let(:clinic) { create(:clinic) }
  let(:user)   { create(:user, :admin, clinic: clinic) }

  # ─── Default View ──────────────────────────────
  describe 'default view' do
    subject(:result) { described_class.render_as_hash(user) }

    it 'bao gồm id'         do expect(result[:id]).to eq(user.id) end
    it 'bao gồm email'      do expect(result[:email]).to eq(user.email) end
    it 'bao gồm first_name' do expect(result[:first_name]).to eq(user.first_name) end
    it 'bao gồm last_name'  do expect(result[:last_name]).to eq(user.last_name) end
    it 'bao gồm full_name'  do expect(result[:full_name]).to eq(user.full_name) end
    it 'bao gồm status'     do expect(result[:status]).to eq(user.status) end
    it 'bao gồm clinic_id'  do expect(result[:clinic_id]).to eq(clinic.id) end

    it 'avatar_url nil khi không có avatar' do
      expect(result[:avatar_url]).to be_nil
    end

    it 'không bao gồm roles trong default view' do
      expect(result).not_to have_key(:roles)
    end
  end

  # ─── With Roles View ───────────────────────────
  describe 'with_roles view' do
    subject(:result) { described_class.render_as_hash(user, view: :with_roles) }

    it 'bao gồm roles array' do
      expect(result[:roles]).to be_an(Array)
      expect(result[:roles]).to include('admin')
    end

    it 'bao gồm primary_role' do
      expect(result[:primary_role]).to eq('admin')
    end

    it 'bao gồm full_name' do
      expect(result[:full_name]).to eq(user.full_name)
    end
  end

  # ─── Detailed View ─────────────────────────────
  describe 'detailed view' do
    # ✅ Dùng user không có patient_profile để test
    subject(:result) { described_class.render_as_hash(user, view: :detailed) }

    it 'bao gồm clinic object' do
      expect(result[:clinic]).to be_a(Hash)
      expect(result[:clinic][:name]).to eq(clinic.name)
    end

    it 'bao gồm sign_in_count' do
      expect(result).to have_key(:sign_in_count)
    end

    it 'doctor_profile nil khi user không phải doctor' do
      expect(result[:doctor_profile]).to be_nil
    end

    it 'patient_profile nil khi user không có patient_profile record' do
      expect(result[:patient_profile]).to be_nil
    end

    context 'khi user là doctor' do
      let(:doctor_user) { create(:user, :doctor, clinic: clinic) }
      let!(:doctor_profile) do
        create(:doctor_profile, user: doctor_user, clinic: clinic)
      end

      it 'bao gồm doctor_profile' do
        result = described_class.render_as_hash(doctor_user, view: :detailed)
        expect(result[:doctor_profile]).to be_a(Hash)
        expect(result[:doctor_profile][:specialization]).to be_present
      end
    end

    context 'khi user là patient có patient_profile' do
      let(:patient_user) { create(:user) }
      let!(:patient_profile) do
        create(:patient_profile, user: patient_user)
      end

      it 'bao gồm patient_profile' do
        result = described_class.render_as_hash(patient_user, view: :detailed)
        expect(result[:patient_profile]).to be_a(Hash)
        expect(result[:patient_profile][:blood_type]).to be_present
      end
    end
  end

  # ─── Collection ────────────────────────────────
  describe 'render collection' do
    let!(:user2) { create(:user, :admin, clinic: clinic) }

    it 'render array of users' do
      result = described_class.render_as_hash([user, user2])
      expect(result).to be_an(Array)
      expect(result.length).to eq(2)
    end
  end
end