# frozen_string_literal: true

class CreateServiceCatalogs < ActiveRecord::Migration[8.1]
  def change
    create_table :service_catalogs do |t|
      t.references :clinic,     null: false, foreign_key: true
      t.references :department, null: true,  foreign_key: true
      t.string  :name,       null: false
      t.text    :description
      t.decimal :base_price, null: false, precision: 10, scale: 2
      t.integer :duration,   null: false, default: 30
      t.string  :status,     null: false, default: 'active'
      t.datetime :deleted_at

      t.timestamps
    end

    add_index :service_catalogs, [:clinic_id, :status]
    add_index :service_catalogs, [:department_id, :status]
    add_index :service_catalogs, :deleted_at
  end
end