# frozen_string_literal: true

class SymptomSynonym < ApplicationRecord
  validates :keyword, presence: true
  validates :normalized_keyword, presence: true
  validates :specialty, presence: true
  validates :weight, numericality: { greater_than: 0 }

  scope :active_only, -> { where(active: true) }
  scope :by_specialty, ->(specialty) { where(specialty: specialty) }

  before_validation :set_normalized_keyword

  private

  def set_normalized_keyword
    self.normalized_keyword = Search::NormalizeQuery.call(keyword)
  end
end