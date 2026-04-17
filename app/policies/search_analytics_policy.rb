# frozen_string_literal: true

class SearchAnalyticsPolicy < ApplicationPolicy
  def index?
    user.present? && (user.has_role?(:admin) || user.has_role?(:super_admin))
  end
end