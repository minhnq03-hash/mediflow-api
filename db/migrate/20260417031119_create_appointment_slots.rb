# frozen_string_literal: true

class CreateAppointmentSlots < ActiveRecord::Migration[8.1]
  def change
    create_table :appointment_slots do |t|
      t.references :doctor_profile, null: false, foreign_key: true
      t.references :room,           null: true,  foreign_key: true
      t.date    :slot_date,    null: false
      t.time    :start_time,   null: false
      t.time    :end_time,     null: false
      t.string  :status,       null: false, default: 'available'
      t.integer :max_capacity, null: false, default: 1
      t.integer :booked_count, null: false, default: 0
      t.datetime :held_until

      t.timestamps
    end

    add_index :appointment_slots, [:doctor_profile_id, :slot_date]
    add_index :appointment_slots, [:slot_date, :status]
    add_index :appointment_slots,
              [:doctor_profile_id, :slot_date, :start_time],
              unique: true,
              name: 'idx_slots_unique_doctor_datetime'
  end
end