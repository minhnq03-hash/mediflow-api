# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Appointments::ConfirmAppointmentService do
  let(:appointment) { create(:appointment, status: :pending) }

  subject(:result) { described_class.call(appointment:) }

  before do
    allow(AppointmentConfirmedNotification).to receive_message_chain(:with, :deliver_later)
  end

  context 'khi appointment đang pending' do
    it 'trả về success' do
      expect(result.success?).to be true
    end

    it 'đổi status thành confirmed' do
      result
      expect(appointment.reload.status).to eq('confirmed')
    end

    it 'gửi notification' do
      result
      expect(AppointmentConfirmedNotification).to have_received(:with)
    end
  end

  context 'khi appointment không phải pending' do
    let(:appointment) { create(:appointment, :confirmed) }

    it 'trả về failure' do
      expect(result.failure?).to be true
    end

    it 'trả về error message' do
      expect(result.errors).to include('Only pending appointments can be confirmed')
    end
  end
end