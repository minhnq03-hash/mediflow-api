# frozen_string_literal: true

class RoomSerializer < BaseSerializer
  fields :id, :name, :room_type, :status, :notes, :clinic_id, :created_at
end