# frozen_string_literal: true

class AuditLog < ApplicationRecord
  # ─── Associations ──────────────────────────────
  belongs_to :user, optional: true
  belongs_to :clinic, optional: true

  # ─── Validations ───────────────────────────────
  validates :action, presence: true

  # ─── Scopes ────────────────────────────────────
  scope :recent, -> { order(created_at: :desc) }
  scope :for_resource, ->(type, id) { where(resource_type: type, resource_id: id) }
  scope :by_user, ->(user_id) { where(user_id: user_id) }
  scope :by_action, ->(action) { where(action: action) }
end