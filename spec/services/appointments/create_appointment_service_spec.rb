# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Appointments::CreateAppointmentService do
  # ✅ slot_date = 3 ngày tới để reminder jobs được schedule
  let(:patient) { create(:user, :patient).tap { |u| u.remove_role(:patient) if u.has_role?(:doctor) } }
  let(:slot) do
    create(:appointment_slot,
      slot_date:  Date.current + 3.days,
      start_time: '09:00',
      end_time:   '09:30'
    )
  end
  let(:service_params) { { appointment_slot_id: slot.id, notes: 'Test' } }

  subject(:result) { described_class.call(params: service_params, patient:) }

  before do
    allow(AppointmentReminder24hJob).to receive(:set).and_return(AppointmentReminder24hJob)
    allow(AppointmentReminder24hJob).to receive(:perform_later)
    allow(AppointmentReminder2hJob).to  receive(:set).and_return(AppointmentReminder2hJob)
    allow(AppointmentReminder2hJob).to  receive(:perform_later)
    allow(AppointmentConfirmedNotification).to receive_message_chain(:with, :deliver_later)
  end

  context 'khi slot available' do
    it 'trả về success' do
      expect(result.success?).to be true
    end

    it 'tạo appointment mới' do
      expect { result }.to change(Appointment, :count).by(1)
    end

    it 'book slot' do
      result
      expect(slot.reload.booked_count).to eq(1)
    end

    it 'trả về appointment trong data' do
      expect(result.data).to be_a(Appointment)
    end

    it 'schedule reminder jobs' do
      result
      expect(AppointmentReminder24hJob).to have_received(:set)
      expect(AppointmentReminder2hJob).to  have_received(:set)
    end

    it 'gửi notification' do
      result
      expect(AppointmentConfirmedNotification).to have_received(:with)
    end
  end

  context 'khi slot đã booked' do
    before { slot.update!(status: :booked, booked_count: slot.max_capacity) }

    it 'trả về failure' do
      expect(result.failure?).to be true
    end

    it 'không tạo appointment' do
      expect { result }.not_to change(Appointment, :count)
    end

    it 'trả về error message' do
      expect(result.errors).to include('Slot not available')
    end
  end

  context 'khi slot không tồn tại' do
    let(:service_params) { { appointment_slot_id: 99_999 } }

    it 'trả về failure' do
      expect(result.failure?).to be true
    end
  end

  context 'khi ActiveRecord::RecordInvalid được raise' do
    before do
      allow_any_instance_of(Appointment)
        .to receive(:save)
        .and_raise(ActiveRecord::RecordInvalid.new(Appointment.new))
    end
  
    it 'trả về failure' do
      expect(result.failure?).to be true
    end
  
    it 'trả về error message từ exception' do
      expect(result.errors.first).to include('Validation failed')
    end
  end
end