# frozen_string_literal: true

class UserPolicy < ApplicationPolicy
  def index?  = admin_or_above?
  def show?   = admin_or_above? || record == user
  def update? = admin_or_above? || record == user
  def destroy? = admin_or_above?
  def manage? = admin_or_above?

  class Scope < ApplicationPolicy::Scope
    def resolve
      if user.super_admin?
        scope.all
      elsif user.admin?
        scope.where(clinic_id: user.clinic_id)
      else
        scope.where(id: user.id)
      end
    end
  end
end