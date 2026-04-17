# frozen_string_literal: true

require 'rails_helper'

RSpec.describe AppointmentReminder2hJob, type: :job do
  let(:appointment) { create(:appointment, :confirmed) }

  before do
    allow(AppointmentMailer).to receive_message_chain(:reminder_email, :deliver_now)
  end

  describe '#perform' do
    context 'khi appointment confirmed' do
      it 'gửi reminder email' do
        described_class.perform_now(appointment.id)
        expect(AppointmentMailer).to have_received(:reminder_email)
      end
    end

    context 'khi appointment không phải confirmed' do
      let(:appointment) { create(:appointment, :cancelled) }

      it 'không gửi email' do
        described_class.perform_now(appointment.id)
        expect(AppointmentMailer).not_to have_received(:reminder_email)
      end
    end

    context 'khi appointment không tồn tại' do
      it 'không raise error' do
        expect { described_class.perform_now(99_999) }.not_to raise_error
      end
    end
  end
end