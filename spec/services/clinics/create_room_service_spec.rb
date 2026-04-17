# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Clinics::CreateRoomService do
  let(:clinic) { create(:clinic) }

  subject(:result) { described_class.call(clinic:, params:) }

  context 'khi params hợp lệ' do
    let(:params) { { name: 'Room 101', room_type: :examination, status: :available } }

    it 'trả về success' do
      expect(result.success?).to be true
    end

    it 'tạo room mới' do
      expect { result }.to change(Room, :count).by(1)
    end

    it 'trả về room trong data' do
      expect(result.data).to be_a(Room)
      expect(result.data.name).to eq('Room 101')
    end
  end

  context 'khi name bị thiếu' do
    let(:params) { { name: '', room_type: :examination } }

    it 'trả về failure' do
      expect(result.failure?).to be true
    end

    it 'không tạo room' do
      expect { result }.not_to change(Room, :count)
    end

    it 'trả về validation error message' do
      expect(result.errors).to include(match(/Name can't be blank/))
    end
  end

  context 'khi room_type không hợp lệ' do
    let(:params) { { name: 'Room X', room_type: :consultation } }

    it 'trả về failure' do
      expect(result.failure?).to be true
    end

    it 'trả về error message' do
      expect(result.errors).to be_present
    end
  end

  context 'khi name trùng trong cùng clinic' do
    before { create(:room, clinic:, name: 'Room 101') }

    let(:params) { { name: 'Room 101', room_type: :examination } }

    it 'trả về failure' do
      expect(result.failure?).to be true
    end

    it 'trả về uniqueness error message' do
      expect(result.errors).to include(match(/already been taken/))
    end
  end

  context 'khi StandardError được raise' do
    let(:params) { { name: 'Room 101', room_type: :examination } }

    before do
      allow_any_instance_of(Room).to receive(:save).and_raise(StandardError, 'DB error')
    end

    it 'trả về failure' do
      expect(result.failure?).to be true
    end

    it 'trả về error message' do
      expect(result.errors).to include('DB error')
    end
  end
end