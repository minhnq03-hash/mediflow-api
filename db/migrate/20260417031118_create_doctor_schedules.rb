# frozen_string_literal: true

class CreateDoctorSchedules < ActiveRecord::Migration[8.1]
  def change
    create_table :doctor_schedules do |t|
      t.references :doctor_profile, null: false, foreign_key: true
      t.references :room,           null: true,  foreign_key: true
      t.integer :day_of_week,  null: false
      t.time    :start_time,   null: false
      t.time    :end_time,     null: false
      t.integer :max_patients, null: false, default: 20
      t.date    :effective_from, null: false
      t.date    :effective_to
      t.boolean :is_active, null: false, default: true

      t.timestamps
    end

    add_index :doctor_schedules, [:doctor_profile_id, :day_of_week]
    add_index :doctor_schedules, [:doctor_profile_id, :is_active]
  end
end