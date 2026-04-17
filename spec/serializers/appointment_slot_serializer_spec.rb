# frozen_string_literal: true

require 'rails_helper'

RSpec.describe AppointmentSlotSerializer do
  let(:slot) do
    create(:appointment_slot,
      max_capacity: 3,
      booked_count: 1,
      start_time:   '08:00',
      end_time:     '08:30'
    )
  end

  subject(:result) { described_class.render_as_hash(slot) }

  it 'includes required fields' do
    expect(result).to include(
      id:                slot.id,
      doctor_profile_id: slot.doctor_profile_id,
      slot_date:         slot.slot_date,
      status:            slot.status,
      max_capacity:      3,
      booked_count:      1
    )
  end

  it 'includes remaining capacity' do
    expect(result[:remaining]).to eq(2)
  end

  it 'trả về start_time format HH:MM' do
    expect(result[:start_time]).to match(/\A\d{2}:\d{2}\z/)
  end

  it 'trả về end_time format HH:MM' do
    expect(result[:end_time]).to match(/\A\d{2}:\d{2}\z/)
  end

  it 'start_time không chứa date 2000-01-01' do
    expect(result[:start_time].to_s).not_to include('2000')
  end
end