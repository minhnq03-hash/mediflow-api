class FixDoctorProfilesDepartmentNullable < ActiveRecord::Migration[8.1]
  def change
    change_column_null :doctor_profiles, :department_id, true

    remove_foreign_key :doctor_profiles, :departments
    add_foreign_key :doctor_profiles, :departments,
                    column: :department_id,
                    on_delete: :nullify

    # Thêm indexes còn thiếu
    add_index :doctor_profiles, :specialization
    add_index :doctor_profiles, :status
  end
end