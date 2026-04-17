# frozen_string_literal: true

class CreateDoctorRatings < ActiveRecord::Migration[8.1]
  def change
    create_table :doctor_ratings do |t|
      t.references :doctor_profile, null: false, foreign_key: true
      t.references :patient,        null: false, foreign_key: { to_table: :users }

      # ✅ unique: true trực tiếp trong references - không cần add_index riêng
      t.references :appointment, null: false, foreign_key: true, index: { unique: true }

      t.integer :rating,  null: false
      t.text    :comment
      t.string  :status,  null: false, default: 'published'

      t.timestamps
    end

    add_index :doctor_ratings, [:doctor_profile_id, :patient_id]
    add_index :doctor_ratings, :rating
  end
end