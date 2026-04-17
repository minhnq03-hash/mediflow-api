# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Appointments::RescheduleAppointmentService do
  let(:old_slot) { create(:appointment_slot, :booked, booked_count: 1) }
  let(:new_slot) { create(:appointment_slot) }
  let(:old_service) { create(:service_catalog) }
  let(:new_service) { create(:service_catalog) }

  let(:appointment) do
    create(
      :appointment,
      :confirmed,
      appointment_slot: old_slot,
      service_catalog: old_service,
      notes: 'Ghi chú cũ'
    )
  end

  subject(:result) do
    described_class.call(
      appointment: appointment,
      params: params
    )
  end

  let(:params) do
    ActionController::Parameters.new(
      new_slot_id: new_slot.id,
      service_catalog_id: new_service.id,
      notes: 'Ghi chú mới'
    )
  end

  describe '#call' do
    context 'when new slot is available' do
      it 'returns success' do
        expect(result.success?).to be true
      end

      it 'updates appointment slot and scheduled info' do
        result
        appointment.reload

        expect(appointment.appointment_slot_id).to eq(new_slot.id)
        expect(appointment.scheduled_date).to eq(new_slot.slot_date)
        expect(appointment.scheduled_time).to eq(new_slot.start_time)
        expect(appointment.room_id).to eq(new_slot.room_id)
      end

      it 'updates service_catalog_id' do
        result
        expect(appointment.reload.service_catalog_id).to eq(new_service.id)
      end

      it 'updates notes' do
        result
        expect(appointment.reload.notes).to eq('Ghi chú mới')
      end

      it 'releases old slot' do
        result
        expect(old_slot.reload.status).to eq('available')
      end

      it 'decrements old slot booked_count' do
        expect { result }.to change { old_slot.reload.booked_count }.by(-1)
      end

      it 'books new slot' do
        result
        expect(new_slot.reload.booked_count).to eq(1)
      end

      it 'resets appointment status to pending' do
        result
        expect(appointment.reload.status).to eq('pending')
      end
    end

    context 'when service_catalog_id and notes are not provided' do
      let(:params) do
        ActionController::Parameters.new(
          new_slot_id: new_slot.id
        )
      end

      it 'keeps existing service_catalog_id' do
        result
        expect(appointment.reload.service_catalog_id).to eq(old_service.id)
      end

      it 'keeps existing notes' do
        result
        expect(appointment.reload.notes).to eq('Ghi chú cũ')
      end
    end

    context 'when notes is blank string' do
      let(:params) do
        ActionController::Parameters.new(
          new_slot_id: new_slot.id,
          service_catalog_id: new_service.id,
          notes: ''
        )
      end

      it 'updates notes to blank' do
        result
        expect(appointment.reload.notes).to eq('')
      end
    end

    context 'when service_catalog_id is nil' do
      let(:params) do
        ActionController::Parameters.new(
          new_slot_id: new_slot.id,
          service_catalog_id: nil,
          notes: 'Giữ note mới'
        )
      end

      it 'allows clearing service_catalog_id' do
        result
        expect(appointment.reload.service_catalog_id).to be_nil
      end
    end

    context 'when new slot is not available' do
      let(:new_slot) { create(:appointment_slot, :full) }

      it 'returns failure' do
        expect(result.failure?).to be true
      end

      it 'does not change appointment slot' do
        result
        expect(appointment.reload.appointment_slot_id).to eq(old_slot.id)
      end

      it 'returns error message' do
        expect(result.errors).to include('New slot not available')
      end
    end

    context 'when new slot does not exist' do
      let(:params) do
        ActionController::Parameters.new(
          new_slot_id: 99_999,
          service_catalog_id: new_service.id,
          notes: 'abc'
        )
      end

      it 'returns failure' do
        expect(result.failure?).to be true
      end

      it 'returns error message' do
        expect(result.errors).to include('New slot not available')
      end
    end
  end
end