# frozen_string_literal: true

class CreateLeaveRequests < ActiveRecord::Migration[8.1]
  def change
    create_table :leave_requests do |t|
      t.references :doctor_profile, null: false, foreign_key: true
      t.bigint  :approved_by_id
      t.date    :start_date, null: false
      t.date    :end_date,   null: false
      t.text    :reason,     null: false
      t.string  :status,     null: false, default: 'pending'
      t.text    :admin_note
      t.datetime :approved_at

      t.timestamps
    end

    add_foreign_key :leave_requests, :users, column: :approved_by_id

    add_index :leave_requests, [:doctor_profile_id, :status]
    add_index :leave_requests, [:start_date, :end_date]
    add_index :leave_requests, :approved_by_id
  end
end