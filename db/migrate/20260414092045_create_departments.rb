# frozen_string_literal: true

class CreateDepartments < ActiveRecord::Migration[8.1]
  def change
    create_table :departments do |t|
      t.references :clinic, null: false, foreign_key: true
      t.string :name, null: false
      t.string :code
      t.text :description
      # 0: active, 1: inactive
      t.integer :status, default: 0, null: false
      t.datetime :deleted_at

      t.timestamps
    end

    add_index :departments, [:clinic_id, :code], unique: true
    add_index :departments, :deleted_at
  end
end