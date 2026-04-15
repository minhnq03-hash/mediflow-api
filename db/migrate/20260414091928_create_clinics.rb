# frozen_string_literal: true

class CreateClinics < ActiveRecord::Migration[8.1]
  def change
    create_table :clinics do |t|
      t.string :name, null: false
      t.string :slug, null: false
      t.string :phone
      t.string :email
      t.string :address
      t.string :city
      t.text :description
      t.string :logo
      # 0: active, 1: inactive, 2: suspended
      t.integer :status, default: 0, null: false
      t.jsonb :settings, default: {}
      t.datetime :deleted_at

      t.timestamps
    end

    add_index :clinics, :slug, unique: true
    add_index :clinics, :status
    add_index :clinics, :deleted_at
    add_index :clinics, :name
  end
end