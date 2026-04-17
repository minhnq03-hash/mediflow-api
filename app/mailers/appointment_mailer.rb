# frozen_string_literal: true

class AppointmentMailer < ApplicationMailer
  def confirmed_email(notification)
    @appointment = notification.params[:appointment]
    @patient     = notification.recipient
    mail(to: @patient.email, subject: '[MediFlow] Appointment Confirmed')
  end

  def cancelled_email(notification)
    @appointment = notification.params[:appointment]
    @patient     = notification.recipient
    mail(to: @patient.email, subject: '[MediFlow] Appointment Cancelled')
  end

  def reminder_email(notification)
    @appointment = notification.params[:appointment]
    @patient     = notification.recipient
    mail(to: @patient.email, subject: '[MediFlow] Appointment Reminder')
  end

  def leave_cancelled_email(notification)
    @appointment = notification.params[:appointment]
    @patient     = notification.recipient
    mail(to: @patient.email, subject: '[MediFlow] Appointment Cancelled - Doctor on Leave')
  end
end