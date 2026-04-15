class Add2faToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :otp_secret,               :string
    add_column :users, :otp_enabled,              :boolean, default: false
    add_column :users, :otp_required_for_login,   :boolean, default: false
    add_column :users, :otp_backup_codes,         :text

    add_column :users, :otp_pending_verification,  :boolean, default: false
    add_column :users, :otp_sent_at,               :datetime
    add_column :users, :otp_code,                  :string
  end
end