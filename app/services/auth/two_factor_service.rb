# frozen_string_literal: true

module Auth
  class TwoFactorService < ApplicationService
    OTP_EXPIRY = 10.minutes

    def initialize(action:, user: nil, code: nil)
      @action = action
      @user   = user
      @code   = code
    end

    def call
      case @action
      when :generate then generate_otp
      when :verify   then verify_otp
      when :disable  then disable_2fa
      end
    end

    private

    # ── Generate & Send OTP ──────────────────────
    def generate_otp
      otp = rand(100_000..999_999).to_s

      @user.update!(
        otp_code:                 otp,
        otp_sent_at:              Time.current,
        otp_pending_verification: true
      )

      # Send email
      UserMailer.send_otp_email(@user, otp).deliver_later

      Rails.logger.info "[2FA] OTP sent to: #{@user.email}"
      success(data: { message: 'OTP sent to your email' })
    rescue StandardError => e
      failure(errors: ["Failed to send OTP: #{e.message}"])
    end

    # ── Verify OTP ───────────────────────────────
    def verify_otp
      unless @user.otp_pending_verification?
        return failure(errors: ['No OTP pending verification'])
      end

      if @user.otp_sent_at < OTP_EXPIRY.ago
        @user.update!(otp_pending_verification: false, otp_code: nil)
        return failure(errors: ['OTP has expired. Please request a new one'])
      end

      unless @user.otp_code == @code
        return failure(errors: ['Invalid OTP code'])
      end

      @user.update!(
        otp_enabled:              true,
        otp_pending_verification: false,
        otp_code:                 nil,
        otp_sent_at:              nil
      )

      Rails.logger.info "[2FA] Verified for: #{@user.email}"
      success(data: { message: '2FA verified successfully' })
    end

    # ── Disable 2FA ──────────────────────────────
    def disable_2fa
      @user.update!(
        otp_enabled:              false,
        otp_pending_verification: false,
        otp_code:                 nil
      )

      success(data: { message: '2FA disabled' })
    end
  end
end