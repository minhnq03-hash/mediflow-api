# frozen_string_literal: true

require 'rails_helper'

RSpec.describe RoomSerializer do
  let(:room) { create(:room) }

  subject(:result) { described_class.render_as_hash(room) }

  it 'includes required fields' do
    expect(result).to include(
      id:        room.id,
      name:      room.name,
      room_type: room.room_type,
      status:    room.status,
      clinic_id: room.clinic_id
    )
  end

  it 'không expose sensitive fields' do
    expect(result).not_to have_key(:deleted_at)
  end
end