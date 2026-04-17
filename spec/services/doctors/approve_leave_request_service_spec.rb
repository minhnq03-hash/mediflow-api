# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Doctors::ApproveLeaveRequestService do
  let(:admin)          { create(:user) }
  let(:doctor_profile) { create(:doctor_profile) }
  let(:leave_request) do
    create(:leave_request,
      doctor_profile:,
      start_date: Date.current + 5.days,
      end_date:   Date.current + 6.days,
      status:     :pending
    )
  end

  let!(:slots_to_block) do
    [Date.current + 5.days, Date.current + 6.days].map do |date|
      create(:appointment_slot,
        doctor_profile:,
        slot_date: date,
        status:    :available
      )
    end
  end

  let!(:affected_appointment) do
    create(:appointment, :confirmed,
      doctor_profile:,
      scheduled_date: Date.current + 5.days
    )
  end

  subject(:result) { described_class.call(leave_request:, admin:, note: 'Approved') }

  before do
    allow(DoctorLeaveNotification).to receive_message_chain(:with, :deliver_later)
  end

  context 'khi leave request đang pending' do
    it 'trả về success' do
      expect(result.success?).to be true
    end

    it 'đổi status thành approved' do
      result
      expect(leave_request.reload.status).to eq('approved')
    end

    it 'set approved_by và approved_at' do
      result
      expect(leave_request.reload.approved_by_id).to eq(admin.id)
      expect(leave_request.reload.approved_at).to     be_present
    end

    it 'block tất cả slots trong range' do
      result
      slots_to_block.each do |slot|
        expect(slot.reload.status).to eq('blocked')
      end
    end

    it 'cancel affected appointments' do
      result
      expect(affected_appointment.reload.status).to eq('cancelled')
    end

    it 'notify patients bị affected' do
      result
      expect(DoctorLeaveNotification).to have_received(:with)
    end
  end

  context 'khi leave request không phải pending' do
    let(:leave_request) { create(:leave_request, :approved, doctor_profile:) }

    it 'trả về failure' do
      expect(result.failure?).to be true
    end

    it 'trả về error message' do
      expect(result.errors).to include('Only pending requests can be approved')
    end
  end

  context 'khi không có slots tồn tại (Case 2)' do
    let!(:slots_to_block) { [] }
  
    it 'trả về success mà không lỗi' do
      expect(result.success?).to be true
    end
  
    it 'vẫn approve leave request' do
      result
      expect(leave_request.reload.status).to eq('approved')
    end
  
    it 'không có slots nào bị block' do
      result
      blocked = AppointmentSlot.where(
        doctor_profile:,
        slot_date: [Date.current + 5.days, Date.current + 6.days],
        status:    :blocked
      )
      expect(blocked.count).to eq(0)
    end
  end
end