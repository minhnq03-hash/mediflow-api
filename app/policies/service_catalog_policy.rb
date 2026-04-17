# frozen_string_literal: true

class ServiceCatalogPolicy < ApplicationPolicy
  def index?   = true
  def show?    = true
  def create?  = admin?
  def update?  = admin?
  def destroy? = admin?

  private

  def admin? = user.has_role?(:admin) || user.has_role?(:super_admin)
end