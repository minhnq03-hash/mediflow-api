class CreateRooms < ActiveRecord::Migration[8.1]
  def change
    create_table :rooms do |t|
      t.references :clinic, null: false, foreign_key: true
      t.references :department, null: false, foreign_key: true
      t.string :name
      t.string :room_number
      t.integer :room_type
      t.integer :status
      t.datetime :deleted_at

      t.timestamps
    end
  end
end
