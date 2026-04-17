# frozen_string_literal: true

class RoomPolicy < ApplicationPolicy
  def index?   = authenticated?
  def show?    = authenticated?
  def create?  = admin?
  def update?  = admin?
  def destroy? = admin?

  private

  def admin?         = user.has_role?(:admin) || user.has_role?(:super_admin)
  def authenticated? = user.present?
end