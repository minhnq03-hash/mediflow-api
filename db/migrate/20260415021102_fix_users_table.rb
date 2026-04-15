# frozen_string_literal: true

class FixUsersTable < ActiveRecord::Migration[8.1]
  def change
    # Fix 1: Thêm jti column (devise-jwt cần)
    unless column_exists?(:users, :jti)
      add_column :users, :jti, :string, null: false, default: ''
      add_index :users, :jti, unique: true
    end

    # Fix 2: Đổi clinic_id_id → clinic_id
    if column_exists?(:users, :clinic_id_id)
      rename_column :users, :clinic_id_id, :clinic_id
    end

    # Fix 3: Thêm các indexes còn thiếu
    unless index_exists?(:users, :phone)
      add_index :users, :phone
    end

    unless index_exists?(:users, :status)
      add_index :users, :status
    end

    unless index_exists?(:users, :deleted_at)
      add_index :users, :deleted_at
    end

    unless index_exists?(:users, [:clinic_id, :status])
      add_index :users, [:clinic_id, :status]
    end
  end
end