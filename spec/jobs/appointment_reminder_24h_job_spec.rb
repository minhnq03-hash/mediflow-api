# frozen_string_literal: true

require 'rails_helper'

RSpec.describe AppointmentReminder24hJob, type: :job do
  let(:appointment) { create(:appointment, :confirmed) }

  before do
    allow(AppointmentMailer).to receive_message_chain(:reminder_email, :deliver_now)
    allow(AppointmentReminderNotification).to receive_message_chain(:with, :deliver_later)
  end

  describe '#perform' do
    context 'khi appointment confirmed' do
      it 'gửi reminder email' do
        described_class.perform_now(appointment.id)
        expect(AppointmentMailer).to have_received(:reminder_email)
      end

      it 'gửi in-app notification' do
        described_class.perform_now(appointment.id)
        expect(AppointmentReminderNotification).to have_received(:with)
      end
    end

    context 'khi appointment đã cancelled' do
      let(:appointment) { create(:appointment, :cancelled) }

      it 'không gửi email' do
        described_class.perform_now(appointment.id)
        expect(AppointmentMailer).not_to have_received(:reminder_email)
      end

      it 'không gửi notification' do
        described_class.perform_now(appointment.id)
        expect(AppointmentReminderNotification).not_to have_received(:with)
      end
    end

    context 'khi appointment không tồn tại' do
      it 'không raise error' do
        expect { described_class.perform_now(99_999) }.not_to raise_error
      end

      it 'không gửi email' do
        described_class.perform_now(99_999)
        expect(AppointmentMailer).not_to have_received(:reminder_email)
      end
    end
  end
end