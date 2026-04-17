# frozen_string_literal: true

class CreateSearchLogs < ActiveRecord::Migration[8.1]
  def change
    create_table :search_logs do |t|
      t.string  :query
      t.string  :normalized_query
      t.string  :suggested_specialty
      t.jsonb   :matched_keywords, default: [], null: false
      t.integer :result_count, default: 0, null: false
      t.references :user, foreign_key: true, null: true
      t.references :clinic, foreign_key: true, null: true

      t.timestamps
    end

    add_index :search_logs, :normalized_query
    add_index :search_logs, :suggested_specialty
    add_index :search_logs, :created_at
    add_index :search_logs, :matched_keywords, using: :gin
  end
end