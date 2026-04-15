class FixJtiDefaultValue < ActiveRecord::Migration[8.1]
  def change
    # Bỏ default empty string
    # devise-jwt sẽ tự generate jti khi tạo user
    change_column_default :users, :jti, from: '', to: nil
    change_column_null :users, :jti, false
  end
end