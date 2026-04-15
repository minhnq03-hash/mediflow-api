# frozen_string_literal: true

module Auditable
  extend ActiveSupport::Concern

  included do
    after_create  :log_create
    after_update  :log_update
    after_destroy :log_destroy
  end

  private

  def log_create
    log_audit('create', {})
  end

  def log_update
    return if saved_changes.blank?

    log_audit('update', saved_changes.except('updated_at'))
  end

  def log_destroy
    log_audit('destroy', {})
  end

  def log_audit(action, changes)
    # Current user từ thread-local storage
    current_user = Current.user
    return unless current_user

    AuditLog.create!(
      user_id: current_user.id,
      clinic_id: try(:clinic_id) || current_user.try(:clinic_id),
      action: action,
      resource_type: self.class.name,
      resource_id: id,
      changes_data: changes
    )
  rescue StandardError => e
    Rails.logger.error "[AuditLog] Failed to log #{action} for #{self.class.name}##{id}: #{e.message}"
  end
end