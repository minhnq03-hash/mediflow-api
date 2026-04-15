# frozen_string_literal: true

class DepartmentPolicy < ApplicationPolicy
  def index?  = true
  def show?   = true
  def create? = admin_or_above?
  def update? = admin_or_above?
  def destroy? = admin_or_above?

  class Scope < ApplicationPolicy::Scope
    def resolve
      if user.super_admin?
        scope.all
      else
        scope.joins(:clinic).where(clinics: { id: user.clinic_id })
      end
    end
  end
end