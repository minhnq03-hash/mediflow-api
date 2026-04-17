# frozen_string_literal: true

class CreateClinicHolidays < ActiveRecord::Migration[8.1]
  def change
    create_table :clinic_holidays do |t|
      t.references :clinic, null: false, foreign_key: true
      t.string  :name,         null: false
      t.date    :date,         null: false
      t.boolean :recurring,    null: false, default: false
      t.string  :holiday_type, null: false, default: 'one_time'
      t.text    :notes
      t.datetime :deleted_at

      t.timestamps
    end

    add_index :clinic_holidays, [:clinic_id, :date]
    add_index :clinic_holidays, :deleted_at
  end
end