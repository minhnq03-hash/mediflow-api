# frozen_string_literal: true

class ServiceCatalog < ApplicationRecord
  belongs_to :clinic
  belongs_to :department, optional: true

  enum :status, { active: 'active', inactive: 'inactive' }, prefix: true

  validates :name,       presence: true
  validates :base_price, presence: true,
                         numericality: { greater_than_or_equal_to: 0 }
  validates :duration,   presence: true,
                         numericality: { greater_than: 0 }

  scope :not_deleted, -> { where(deleted_at: nil) }
  scope :active,      -> { not_deleted.status_active }
  scope :ordered,     -> { order(:name) }
  scope :by_dept,     ->(dept_id) { where(department_id: dept_id) }

  def soft_delete! = update!(deleted_at: Time.current)
end