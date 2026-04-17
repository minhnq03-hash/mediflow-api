# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Doctors::CreateLeaveRequestService do
  let(:doctor_profile) { create(:doctor_profile) }
  let(:valid_params) do
    {
      start_date: Date.current + 7.days,
      end_date:   Date.current + 8.days,
      reason:     'Personal'
    }
  end

  subject(:result) { described_class.call(doctor_profile:, params: valid_params) }

  context 'khi params hợp lệ' do
    it 'trả về success' do
      expect(result.success?).to be true
    end

    it 'tạo leave request' do
      expect { result }.to change(LeaveRequest, :count).by(1)
    end

    it 'trả về leave request trong data' do
      expect(result.data).to be_a(LeaveRequest)
      expect(result.data.status).to eq('pending')
    end
  end

  context 'khi params không hợp lệ' do
    let(:valid_params) { { start_date: nil, end_date: nil, reason: '' } }

    it 'trả về failure' do
      expect(result.failure?).to be true
    end

    it 'không tạo leave request' do
      expect { result }.not_to change(LeaveRequest, :count)
    end
  end
end