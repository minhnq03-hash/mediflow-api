# frozen_string_literal: true

class RefreshDoctorRatingCacheJob < ApplicationJob
  queue_as :default

  def perform(doctor_profile_id)
    doctor_profile = DoctorProfile.find_by(id: doctor_profile_id)
    doctor_profile&.refresh_rating_cache!
  ensure
    redis.del(redis_key(doctor_profile_id))
  end

  private

  def redis
    Redis.current
  end

  def redis_key(doctor_profile_id)
    "doctor_rating_cache_refresh:#{doctor_profile_id}"
  end
end