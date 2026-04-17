# frozen_string_literal: true

class AddInvitationFieldsToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :invitation_token,       :string
    add_column :users, :invitation_sent_at,     :datetime
    add_column :users, :invitation_accepted_at, :datetime
    add_column :users, :invited_by_id,          :bigint

    add_index :users, :invitation_token, unique: true
    add_index :users, :invited_by_id
  end
end