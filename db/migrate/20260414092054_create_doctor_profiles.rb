# frozen_string_literal: true

class CreateDoctorProfiles < ActiveRecord::Migration[8.1]
  def change
    create_table :doctor_profiles do |t|
      t.references :user, null: false, foreign_key: true
      t.references :clinic, null: false, foreign_key: true
      t.references :department, null: true, foreign_key: true
      t.string :specialization
      t.string :license_number
      t.integer :years_of_experience, default: 0
      t.text :education
      t.text :bio
      t.decimal :consultation_fee, precision: 15, scale: 2, default: 0
      # 0: active, 1: inactive, 2: on_leave
      t.integer :status, default: 0, null: false

      t.timestamps
    end

    add_index :doctor_profiles, :license_number, unique: true
    add_index :doctor_profiles, :specialization
    add_index :doctor_profiles, :status
  end
end