# frozen_string_literal: true

class LoginHistory < ApplicationRecord
  belongs_to :user

  scope :recent, -> { order(sign_in_at: :desc) }
  scope :active, -> { where(sign_out_at: nil) }

  def self.log_sign_in(user, request)
    create!(
      user:        user,
      ip_address:  request.remote_ip,
      user_agent:  request.user_agent,
      device_type: detect_device(request.user_agent),
      browser:     detect_browser(request.user_agent),
      os:          detect_os(request.user_agent),
      sign_in_at:  Time.current
    )
  rescue StandardError => e
    Rails.logger.error "[LoginHistory] Failed: #{e.message}"
  end

  def self.log_sign_out(user)
    where(user: user, sign_out_at: nil)
      .order(sign_in_at: :desc)
      .first
      &.update!(sign_out_at: Time.current)
  rescue StandardError => e
    Rails.logger.error "[LoginHistory] Sign out log failed: #{e.message}"
  end

  private

  def self.detect_device(user_agent)
    return 'mobile'  if user_agent&.match?(/Mobile|Android|iPhone/i)
    return 'tablet'  if user_agent&.match?(/iPad|Tablet/i)
    'desktop'
  end

  def self.detect_browser(user_agent)
    return 'Chrome'  if user_agent&.match?(/Chrome/i)
    return 'Firefox' if user_agent&.match?(/Firefox/i)
    return 'Safari'  if user_agent&.match?(/Safari/i)
    return 'Edge'    if user_agent&.match?(/Edge/i)
    'Unknown'
  end

  def self.detect_os(user_agent)
    return 'iOS'     if user_agent&.match?(/iPhone|iPad/i)
    return 'Android' if user_agent&.match?(/Android/i)   # ← Android phải trước Linux!
    return 'Windows' if user_agent&.match?(/Windows/i)
    return 'macOS'   if user_agent&.match?(/Mac OS/i)
    return 'Linux'   if user_agent&.match?(/Linux/i)
    'Unknown'
  end
end