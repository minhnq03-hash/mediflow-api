# frozen_string_literal: true

class CreateSearchQueryStats < ActiveRecord::Migration[8.1]
  def change
    create_table :search_query_stats do |t|
      t.date    :stat_date, null: false
      t.string  :normalized_query, null: false
      t.string  :suggested_specialty
      t.integer :search_count, default: 0, null: false
      t.integer :zero_result_count, default: 0, null: false

      t.timestamps
    end

    add_index :search_query_stats, :stat_date
    add_index :search_query_stats, :normalized_query
    add_index :search_query_stats, :suggested_specialty
    add_index :search_query_stats,
              [:stat_date, :normalized_query, :suggested_specialty],
              unique: true,
              name: 'idx_search_query_stats_unique_daily_query_specialty'
  end
end