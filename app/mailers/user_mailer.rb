# frozen_string_literal: true

class UserMailer < ApplicationMailer
  def send_otp_email(user, otp)
    @user = user
    @otp  = otp

    mail(
      to:      user.email,
      subject: '[MediFlow] Your verification code'
    )
  end

  def invitation_email(user)
    @user             = user
    @invitation_link  = "#{ENV.fetch('FRONTEND_URL')}/auth/accept-invitation?token=#{user.invitation_token}"
    @expires_in       = '48 hours'
    mail(to: user.email, subject: '[MediFlow] You have been invited')
  end
end