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
end