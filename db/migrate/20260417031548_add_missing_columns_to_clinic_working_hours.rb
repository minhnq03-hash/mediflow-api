# frozen_string_literal: true

class AddMissingColumnsToClinicWorkingHours < ActiveRecord::Migration[8.1]
  def change
    # Thêm slot config - core của appointment system
    add_column :clinic_working_hours, :slot_duration, :integer, default: 30, null: false
    add_column :clinic_working_hours, :max_per_slot,  :integer, default: 1,  null: false
    # is_open thay thế is_closed (naming chuẩn hơn)
    add_column :clinic_working_hours, :is_open, :boolean, default: true, null: false

    add_index :clinic_working_hours, [:clinic_id, :day_of_week], unique: true
  end
end