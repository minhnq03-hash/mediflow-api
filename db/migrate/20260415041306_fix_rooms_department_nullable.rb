class FixRoomsDepartmentNullable < ActiveRecord::Migration[8.1]
  def change
    change_column_null :rooms, :department_id, true

    remove_foreign_key :rooms, :departments
    add_foreign_key :rooms, :departments,
                    column: :department_id,
                    on_delete: :nullify

    # Thêm indexes còn thiếu
    add_index :rooms, :status
    add_index :rooms, :room_number
    add_index :rooms, [:clinic_id, :room_number], unique: true
  end
end