# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Appointments::CancelAppointmentService do
  let(:patient)      { create(:user) }
  let(:doctor_user)  { create(:user) }
  let(:appointment)  { create(:appointment, :confirmed, patient:) }

  before do
    allow(AppointmentCancelledNotification).to receive_message_chain(:with, :deliver_later)
    allow(Rails.logger).to receive(:warn)
  end

  subject(:result) do
    described_class.call(
      appointment:  appointment,
      cancelled_by: patient,
      reason:       'Cannot attend'
    )
  end

  # ─── Success ─────────────────────────────────────────────────────
  context 'khi appointment có thể cancel' do
    it 'trả về success' do
      expect(result.success?).to be true
    end

    it 'đổi status thành cancelled' do
      result
      expect(appointment.reload.status).to eq('cancelled')
    end

    it 'lưu cancel_reason' do
      result
      expect(appointment.reload.cancel_reason).to eq('Cannot attend')
    end

    it 'gửi notification' do
      result
      expect(AppointmentCancelledNotification).to have_received(:with)
    end
  end

  # ─── Late cancel ──────────────────────────────────────────────────
  context 'khi cancel trong vòng 24h (late cancel)' do
    let(:appointment) do
      # ✅ Tạo appointment trong tương lai nhưng < 24h
      # scheduled_time = 3h từ bây giờ → > 2h (pass validation) nhưng < 24h (late cancel)
      appt = build(:appointment, :confirmed,
        patient:,
        scheduled_date: Date.current,
        scheduled_time: 3.hours.from_now.strftime('%H:%M')
      )
      appt.save(validate: false)
      appt
    end
  
    it 'trả về success nhưng log warning' do
      result
      expect(Rails.logger).to have_received(:warn).with(/Late cancel/)
    end
  end

  # ─── Doctor cancel ────────────────────────────────────────────────
  context 'khi doctor cancel' do
    before { allow(doctor_user).to receive(:has_role?).with(:doctor).and_return(true) }

    subject(:result) do
      described_class.call(appointment:, cancelled_by: doctor_user, reason: 'Emergency')
    end

    it 'trả về success' do
      expect(result.success?).to be true
    end

    it 'không log late cancel warning' do
      result
      expect(Rails.logger).not_to have_received(:warn).with(/Late cancel/)
    end
  end

  # ─── Cannot cancel ────────────────────────────────────────────────
  context 'khi appointment đã completed' do
    let(:appointment) { create(:appointment, :completed, patient:) }

    it 'trả về failure' do
      expect(result.failure?).to be true
    end

    it 'trả về error message' do
      expect(result.errors).to include('Cannot cancel this appointment')
    end
  end
end