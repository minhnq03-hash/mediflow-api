class CreateLoginHistories < ActiveRecord::Migration[8.1]
  def change
    create_table :login_histories do |t|
      t.references :user,       null: false, foreign_key: true
      t.string     :ip_address
      t.string     :user_agent
      t.string     :device_type
      t.string     :browser
      t.string     :os
      t.datetime   :sign_in_at
      t.datetime   :sign_out_at

      t.timestamps
    end

    add_index :login_histories, [:user_id, :sign_in_at]
  end
end