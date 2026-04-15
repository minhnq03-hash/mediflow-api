# frozen_string_literal: true

module Statusable
  extend ActiveSupport::Concern

  included do
    scope :active, -> { where(status: :active) }
    scope :inactive, -> { where(status: :inactive) }
  end
end