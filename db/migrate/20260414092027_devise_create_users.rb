# frozen_string_literal: true

class DeviseCreateUsers < ActiveRecord::Migration[8.1]
  def change
    create_table :users do |t|
      t.string :first_name,  null: false
      t.string :last_name,   null: false
      t.string :phone
      t.date   :date_of_birth
      t.integer :gender,     default: 0
      t.string  :avatar
      t.integer :status,     default: 3, null: false
      t.integer :clinic_id             # ← không dùng references ở đây
      t.datetime :last_sign_in_at
      t.integer  :sign_in_count, default: 0
      t.datetime :deleted_at

      ## Devise
      t.string :email,              null: false, default: ''
      t.string :encrypted_password, null: false, default: ''
      t.string :reset_password_token
      t.datetime :reset_password_sent_at
      t.datetime :remember_created_at

      ## JWT
      t.string :jti, null: false

      t.timestamps
    end

    add_index :users, :email,                unique: true
    add_index :users, :reset_password_token, unique: true
    add_index :users, :jti,                  unique: true
    add_index :users, :phone
    add_index :users, :status
    add_index :users, :deleted_at
    add_index :users, :clinic_id
    add_index :users, [:clinic_id, :status]

    # Foreign key thêm sau khi clinics table đã có
    add_foreign_key :users, :clinics, column: :clinic_id
  end
end