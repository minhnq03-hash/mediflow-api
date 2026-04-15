# frozen_string_literal: true

class CreatePatientProfiles < ActiveRecord::Migration[8.1]
  def change
    create_table :patient_profiles do |t|
      t.references :user, null: false, foreign_key: true
      t.string :blood_type
      t.text :allergies
      t.text :chronic_diseases
      t.string :emergency_contact_name
      t.string :emergency_contact_phone
      t.string :insurance_number
      t.string :insurance_provider
      t.text :notes

      t.timestamps
    end

    add_index :patient_profiles, :insurance_number
  end
end