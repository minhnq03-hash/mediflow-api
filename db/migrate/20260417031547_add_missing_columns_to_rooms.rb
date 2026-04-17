# frozen_string_literal: true

class AddMissingColumnsToRooms < ActiveRecord::Migration[8.1]
  def change
    # Phase 1 dùng integer enum → đổi sang string enum cho rõ ràng
    # Thêm notes, fix indexes
    add_column :rooms, :notes, :text

    # Phase 1 thiếu indexes quan trọng
    add_index :rooms, [:clinic_id, :status]
    add_index :rooms, [:clinic_id, :room_type]
    add_index :rooms, :deleted_at
  end
end