# frozen_string_literal: true

module Doctors
  class EnqueueRefreshRatingCacheService < ApplicationService
    LOCK_TTL = ENV.fetch('DOCTOR_RATING_CACHE_REFRESH_LOCK_TTL', 30).to_i

    def initialize(doctor_profile_id:)
      @doctor_profile_id = doctor_profile_id
    end

    def call
      return if @doctor_profile_id.blank?

      return unless acquire_lock

      RefreshDoctorRatingCacheJob.perform_later(@doctor_profile_id)
      true
    rescue StandardError => e
      Rails.logger.error("[DoctorRatingCache] Failed to enqueue refresh for doctor #{@doctor_profile_id}: #{e.message}")
      false
    end

    private

    def acquire_lock
      redis.set(redis_key, '1', nx: true, ex: LOCK_TTL)
    end

    def redis_key
      "doctor_rating_cache_refresh:#{@doctor_profile_id}"
    end

    def redis
      @redis ||= Redis.current
    end
  end
end