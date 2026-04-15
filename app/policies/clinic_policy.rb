# frozen_string_literal: true

class ClinicPolicy < ApplicationPolicy
  def index?   = true
  def show?    = true
  def create?  = user.super_admin?
  def update?  = user.super_admin? || (user.admin? && user.clinic_id == record.id)
  def destroy? = user.super_admin?
  def manage?  = user.super_admin?

  class Scope < ApplicationPolicy::Scope
    def resolve
      if user.super_admin?
        scope.all
      elsif user.admin?
        scope.where(id: user.clinic_id)
      else
        scope.status_active
      end
    end
  end
end