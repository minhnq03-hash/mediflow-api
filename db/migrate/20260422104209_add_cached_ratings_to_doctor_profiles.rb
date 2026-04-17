# frozen_string_literal: true

class AddCachedRatingsToDoctorProfiles < ActiveRecord::Migration[8.1]
  def change
    add_column :doctor_profiles, :average_rating_cached, :decimal, precision: 3, scale: 2, default: 0.0, null: false
    add_column :doctor_profiles, :total_ratings_cached, :integer, default: 0, null: false

    add_index :doctor_profiles, :average_rating_cached
    add_index :doctor_profiles, :total_ratings_cached
  end
end