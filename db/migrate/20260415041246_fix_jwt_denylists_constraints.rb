class FixJwtDenylistsConstraints < ActiveRecord::Migration[8.1]
  def change
    change_column_null :jwt_denylists, :jti, false
    change_column_null :jwt_denylists, :exp, false

    add_index :jwt_denylists, :jti, unique: true
    add_index :jwt_denylists, :exp
  end
end