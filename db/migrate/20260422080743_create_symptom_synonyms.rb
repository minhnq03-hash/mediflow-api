# frozen_string_literal: true

class CreateSymptomSynonyms < ActiveRecord::Migration[8.1]
  def change
    create_table :symptom_synonyms do |t|
      t.string  :keyword, null: false
      t.string  :normalized_keyword, null: false
      t.string  :specialty, null: false
      t.integer :weight, default: 10, null: false
      t.boolean :active, default: true, null: false

      t.timestamps
    end

    add_index :symptom_synonyms, :normalized_keyword
    add_index :symptom_synonyms, :specialty
    add_index :symptom_synonyms, :active
    add_index :symptom_synonyms, [:normalized_keyword, :specialty], unique: true, name: 'idx_symptom_synonyms_unique_keyword_specialty'
  end
end