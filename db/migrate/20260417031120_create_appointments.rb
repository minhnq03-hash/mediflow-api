# frozen_string_literal: true

class CreateAppointments < ActiveRecord::Migration[8.1]
  def change
    create_table :appointments do |t|
      t.references :clinic,           null: false, foreign_key: true
      t.references :doctor_profile,   null: false, foreign_key: true
      t.references :appointment_slot, null: true,  foreign_key: true
      t.references :room,             null: true,  foreign_key: true
      t.references :service_catalog,  null: true,  foreign_key: true

      # patient → users table
      t.bigint :patient_id, null: false
      t.index  :patient_id

      t.date    :scheduled_date, null: false
      t.time    :scheduled_time, null: false
      t.string  :status,            null: false, default: 'pending'
      t.string  :appointment_type,  null: false, default: 'scheduled'
      t.integer :queue_number
      t.datetime :checked_in_at
      t.text    :notes
      t.text    :cancel_reason
      t.boolean :is_flagged, null: false, default: false

      t.timestamps
    end

    add_foreign_key :appointments, :users, column: :patient_id

    add_index :appointments, [:doctor_profile_id, :scheduled_date]
    add_index :appointments, [:patient_id, :status]
    add_index :appointments, [:clinic_id, :scheduled_date]
    add_index :appointments, [:status, :scheduled_date]
  end
end