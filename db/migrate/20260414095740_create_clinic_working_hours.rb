class CreateClinicWorkingHours < ActiveRecord::Migration[8.1]
  def change
    create_table :clinic_working_hours do |t|
      t.references :clinic, null: false, foreign_key: true
      t.integer :day_of_week
      t.time :open_time
      t.time :close_time
      t.boolean :is_closed
      t.datetime :deleted_at

      t.timestamps
    end
  end
end
