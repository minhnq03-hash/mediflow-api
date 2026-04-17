# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Doctors::EnqueueRefreshRatingCacheService do
  describe '.call' do
    let(:doctor_profile_id) { 123 }
    let(:redis) { instance_double('Redis') }
    let(:service_instance) { described_class.new(doctor_profile_id: doctor_profile_id) }

    before do
      allow(described_class).to receive(:new).and_return(service_instance)
      allow(service_instance).to receive(:redis).and_return(redis)
    end

    context 'when doctor_profile_id is blank' do
      let(:doctor_profile_id) { nil }

      it 'returns nil and does not enqueue any job' do
        expect(RefreshDoctorRatingCacheJob).not_to receive(:perform_later)

        result = described_class.call(doctor_profile_id: doctor_profile_id)

        expect(result).to be_nil
      end
    end

    context 'when redis lock is acquired successfully' do
      before do
        allow(redis).to receive(:set).and_return(true)
        allow(RefreshDoctorRatingCacheJob).to receive(:perform_later)
      end

      it 'enqueues refresh job' do
        result = described_class.call(doctor_profile_id: doctor_profile_id)

        expect(redis).to have_received(:set).with(
          "doctor_rating_cache_refresh:#{doctor_profile_id}",
          '1',
          nx: true,
          ex: described_class::LOCK_TTL
        )
        expect(RefreshDoctorRatingCacheJob).to have_received(:perform_later).with(doctor_profile_id)
        expect(result).to eq(true)
      end
    end

    context 'when redis lock already exists' do
      before do
        allow(redis).to receive(:set).and_return(false)
        allow(RefreshDoctorRatingCacheJob).to receive(:perform_later)
      end

      it 'does not enqueue duplicate refresh job' do
        result = described_class.call(doctor_profile_id: doctor_profile_id)

        expect(RefreshDoctorRatingCacheJob).not_to have_received(:perform_later)
        expect(result).to be_nil
      end
    end

    context 'when redis raises an error' do
      before do
        allow(redis).to receive(:set).and_raise(StandardError, 'Redis failure')
        allow(Rails.logger).to receive(:error)
      end

      it 'logs the error and returns false' do
        result = described_class.call(doctor_profile_id: doctor_profile_id)

        expect(Rails.logger).to have_received(:error).with(
          include("Failed to enqueue refresh for doctor #{doctor_profile_id}")
        )
        expect(result).to eq(false)
      end
    end
  end
end