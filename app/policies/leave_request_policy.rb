# frozen_string_literal: true

class LeaveRequestPolicy < ApplicationPolicy
  def index?   = admin_or_doctor?
  def show?    = owner_or_admin?
  def create?  = user.has_role?(:doctor)
  def approve? = user.has_role?(:admin) || user.has_role?(:super_admin)
  def reject?  = approve?

  private

  def owner_or_admin?
    user.doctor_profile&.id == record.doctor_profile_id ||
      user.has_role?(:admin) ||
      user.has_role?(:super_admin)
  end

  def admin_or_doctor?
    user.has_role?(:admin) || user.has_role?(:super_admin) || user.has_role?(:doctor)
  end
end