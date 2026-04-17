# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Doctors::SearchDoctorsService do
  let(:clinic) { create(:clinic) }
  let(:department) { create(:department, clinic: clinic) }

  let(:internal_user) { create(:user, :doctor, clinic: clinic, email: 'internal@example.com') }
  let(:gastro_user)   { create(:user, :doctor, clinic: clinic, email: 'gastro@example.com') }
  let(:derma_user)    { create(:user, :doctor, clinic: clinic, email: 'derma@example.com') }

  let!(:internal_doctor) do
    create(
      :doctor_profile,
      user: internal_user,
      clinic: clinic,
      department: department,
      specialization: 'Internal Medicine',
      bio: 'Khám sốt cao, cảm cúm, mệt mỏi',
      consultation_fee: 300_000,
      years_of_experience: 10,
      status: :active,
      updated_at: 3.days.ago
    )
  end

  let!(:gastro_doctor) do
    create(
      :doctor_profile,
      user: gastro_user,
      clinic: clinic,
      department: department,
      specialization: 'Gastroenterology',
      bio: 'Khám đau bụng, nôn mửa, buồn nôn',
      consultation_fee: 400_000,
      years_of_experience: 8,
      status: :active,
      updated_at: 2.days.ago
    )
  end

  let!(:derma_doctor) do
    create(
      :doctor_profile,
      user: derma_user,
      clinic: clinic,
      department: department,
      specialization: 'Dermatology',
      bio: 'Khám mụn, dị ứng và bệnh lý da liễu',
      consultation_fee: 350_000,
      years_of_experience: 6,
      status: :active,
      updated_at: 1.day.ago
    )
  end

  let(:scope) { DoctorProfile.all }

  before do
    create(
      :symptom_synonym,
      keyword: 'đau bụng',
      normalized_keyword: 'dau bung',
      specialty: 'Gastroenterology',
      weight: 15
    )

    create(
      :symptom_synonym,
      keyword: 'sốt cao',
      normalized_keyword: 'sot cao',
      specialty: 'Internal Medicine',
      weight: 15
    )

    create(
      :symptom_synonym,
      keyword: 'mụn',
      normalized_keyword: 'mun',
      specialty: 'Dermatology',
      weight: 10
    )
  end

  describe '.call' do
    context 'when query matches a symptom synonym' do
      it 'infers specialty and returns matching doctors' do
        result = described_class.call(scope: scope, query: 'đau bụng')

        expect(result[:suggested_specialty]).to eq('Gastroenterology')
        expect(result[:normalized_query]).to eq('dau bung')
        expect(result[:matched_keywords]).to include('dau bung')
        expect(result[:doctors]).to contain_exactly(gastro_doctor)
        expect(result[:total_count]).to eq(1)
      end
    end

    context 'when specialty is explicitly provided' do
      it 'returns doctors from that specialty only' do
        result = described_class.call(
          scope: scope,
          query: '',
          specialty: 'Dermatology'
        )

        expect(result[:suggested_specialty]).to eq('Dermatology')
        expect(result[:doctors]).to contain_exactly(derma_doctor)
      end
    end

    context 'when filtering by fee range' do
      it 'returns doctors within fee range' do
        result = described_class.call(
          scope: scope,
          query: '',
          min_fee: 350_000,
          max_fee: 450_000
        )

        expect(result[:doctors]).to contain_exactly(gastro_doctor, derma_doctor)
      end
    end

    context 'when sorting by experience' do
      it 'orders doctors by years_of_experience descending' do
        result = described_class.call(
          scope: scope,
          query: '',
          sort_by: 'experience'
        )

        expect(result[:doctors].map(&:id)).to eq(
          [internal_doctor, gastro_doctor, derma_doctor].map(&:id)
        )
      end
    end

    context 'when sorting by price ascending' do
      it 'orders doctors by consultation_fee ascending' do
        result = described_class.call(
          scope: scope,
          query: '',
          sort_by: 'price_asc'
        )

        expect(result[:doctors].map(&:id)).to eq(
          [internal_doctor, derma_doctor, gastro_doctor].map(&:id)
        )
      end
    end

    context 'when sorting by price descending' do
      it 'orders doctors by consultation_fee descending' do
        result = described_class.call(
          scope: scope,
          query: '',
          sort_by: 'price_desc'
        )

        expect(result[:doctors].map(&:id)).to eq(
          [gastro_doctor, derma_doctor, internal_doctor].map(&:id)
        )
      end
    end

    context 'when sort_by is default and specialty is inferred' do
      it 'orders matching doctors by years_of_experience descending' do
        another_gastro_user = create(:user, :doctor, clinic: clinic, email: 'gastro2@example.com')
        another_gastro_doctor = create(
          :doctor_profile,
          user: another_gastro_user,
          clinic: clinic,
          department: department,
          specialization: 'Gastroenterology',
          bio: 'Khám tiêu hóa',
          consultation_fee: 380_000,
          years_of_experience: 5,
          status: :active,
          updated_at: Time.current
        )

        result = described_class.call(
          scope: scope,
          query: 'đau bụng'
        )

        expect(result[:suggested_specialty]).to eq('Gastroenterology')
        expect(result[:doctors].map(&:id)).to eq(
          [gastro_doctor, another_gastro_doctor].map(&:id)
        )
      end
    end

    context 'when sort_by is default and query is present without inferred specialty' do
      it 'orders searched doctors by years_of_experience descending' do
        result = described_class.call(
          scope: scope,
          query: 'Internal'
        )
    
        expect(result[:suggested_specialty]).to be_nil
        expect(result[:doctors].first).to eq(internal_doctor)
      end
    end

    context 'when sort_by is default and no query is provided' do
      it 'falls back to ordered scope' do
        result = described_class.call(
          scope: scope,
          query: '',
          sort_by: 'rating'
        )

        expected = DoctorProfile.active_doctors.includes(:user, :department).ordered.map(&:id)
        expect(result[:doctors].map(&:id)).to eq(expected)
      end
    end

    context 'when no query or specialty matches' do
      it 'returns zero results for an unknown symptom query' do
        result = described_class.call(scope: scope, query: 'abcxyz')

        expect(result[:doctors]).to be_empty
        expect(result[:total_count]).to eq(0)
        expect(result[:suggested_specialty]).to be_nil
      end
    end

    context 'when inactive doctors exist' do
      let!(:inactive_user) { create(:user, :doctor, clinic: clinic, email: 'inactive@example.com') }
      let!(:inactive_doctor) do
        create(
          :doctor_profile,
          user: inactive_user,
          clinic: clinic,
          department: department,
          specialization: 'Gastroenterology',
          status: :inactive
        )
      end

      it 'does not include inactive doctors in results' do
        result = described_class.call(scope: scope, query: 'đau bụng')

        expect(result[:doctors]).to contain_exactly(gastro_doctor)
        expect(result[:doctors]).not_to include(inactive_doctor)
      end
    end
  end
end