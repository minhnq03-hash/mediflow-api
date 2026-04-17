# frozen_string_literal: true

class AddIsFlaggedToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :is_flagged, :boolean, null: false, default: false
    add_index  :users, :is_flagged
  end
end