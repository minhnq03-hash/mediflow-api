# frozen_string_literal: true

require 'rails_helper'

RSpec.describe RefreshDoctorRatingCacheJob, type: :job do
  describe '#perform' do
    let(:doctor_profile) { instance_double(DoctorProfile, refresh_rating_cache!: true) }
    let(:redis) { instance_double('Redis', del: true) }
    let(:doctor_profile_id) { 99 }
    let(:job_instance) { described_class.new }

    before do
      allow(DoctorProfile).to receive(:find_by).with(id: doctor_profile_id).and_return(doctor_profile)
      allow(job_instance).to receive(:redis).and_return(redis)
    end

    context 'when doctor profile exists' do
      it 'refreshes doctor rating cache' do
        job_instance.perform(doctor_profile_id)

        expect(doctor_profile).to have_received(:refresh_rating_cache!)
      end

      it 'clears debounce redis key after job execution' do
        job_instance.perform(doctor_profile_id)

        expect(redis).to have_received(:del).with("doctor_rating_cache_refresh:#{doctor_profile_id}")
      end
    end

    context 'when doctor profile does not exist' do
      before do
        allow(DoctorProfile).to receive(:find_by).with(id: doctor_profile_id).and_return(nil)
      end

      it 'still clears redis key' do
        job_instance.perform(doctor_profile_id)

        expect(redis).to have_received(:del).with("doctor_rating_cache_refresh:#{doctor_profile_id}")
      end
    end

    context 'when refresh_rating_cache! raises an error' do
      before do
        allow(doctor_profile).to receive(:refresh_rating_cache!).and_raise(StandardError, 'refresh failed')
      end

      it 'still clears redis key in ensure block' do
        expect do
          job_instance.perform(doctor_profile_id)
        end.to raise_error(StandardError, 'refresh failed')

        expect(redis).to have_received(:del).with("doctor_rating_cache_refresh:#{doctor_profile_id}")
      end
    end
  end
end