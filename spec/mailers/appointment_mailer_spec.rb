# frozen_string_literal: true

require 'rails_helper'

RSpec.describe AppointmentMailer, type: :mailer do
  let(:clinic)         { create(:clinic) }
  let(:doctor_profile) { create(:doctor_profile, clinic:) }
  let(:patient)        { create(:user) }
  let(:appointment) do
    create(:appointment,
      clinic:,
      doctor_profile:,
      patient:,
      scheduled_date: Date.current + 3.days,
      scheduled_time: '09:00'
    )
  end

  # Helper tạo notification mock
  def build_notification(params)
    double('notification', params:, recipient: patient)
  end

  # ─── confirmed_email ─────────────────────────────────────────────
  describe '#confirmed_email' do
    let(:notification) { build_notification({ appointment: }) }
    let(:mail)         { described_class.confirmed_email(notification) }

    it 'gửi đến đúng email patient' do
      expect(mail.to).to include(patient.email)
    end

    it 'có subject đúng' do
      expect(mail.subject).to eq('[MediFlow] Appointment Confirmed')
    end

    it 'body chứa ngày hẹn' do
      expect(CGI.unescapeHTML(mail.body.encoded))
        .to include(appointment.scheduled_date.strftime('%d/%m/%Y'))
    end
  end

  # ─── cancelled_email ─────────────────────────────────────────────
  describe '#cancelled_email' do
    let(:notification) { build_notification({ appointment: }) }
    let(:mail)         { described_class.cancelled_email(notification) }

    it 'gửi đến đúng email patient' do
      expect(mail.to).to include(patient.email)
    end

    it 'có subject đúng' do
      expect(mail.subject).to eq('[MediFlow] Appointment Cancelled')
    end

    it 'body chứa ngày hẹn' do
      expect(CGI.unescapeHTML(mail.body.encoded))
        .to include(appointment.scheduled_date.strftime('%d/%m/%Y'))
    end
  end

  # ─── reminder_email ──────────────────────────────────────────────
  describe '#reminder_email' do
    let(:notification) { build_notification({ appointment: }) }
    let(:mail)         { described_class.reminder_email(notification) }

    it 'gửi đến đúng email patient' do
      expect(mail.to).to include(patient.email)
    end

    it 'có subject đúng' do
      expect(mail.subject).to eq('[MediFlow] Appointment Reminder')
    end

    it 'body chứa ngày hẹn' do
      expect(CGI.unescapeHTML(mail.body.encoded))
        .to include(appointment.scheduled_date.strftime('%d/%m/%Y'))
    end
  end

  # ─── leave_cancelled_email ───────────────────────────────────────
  describe '#leave_cancelled_email' do
    let(:leave)        { create(:leave_request, doctor_profile:) }
    let(:notification) { build_notification({ appointment:, leave: }) }
    let(:mail)         { described_class.leave_cancelled_email(notification) }

    it 'gửi đến đúng email patient' do
      expect(mail.to).to include(patient.email)
    end

    it 'có subject đúng' do
      expect(mail.subject).to eq('[MediFlow] Appointment Cancelled - Doctor on Leave')
    end

    it 'body chứa ngày hẹn' do
      expect(CGI.unescapeHTML(mail.body.encoded))
        .to include(appointment.scheduled_date.strftime('%d/%m/%Y'))
    end
  end
end