# frozen_string_literal: true

class DoctorRatingPolicy < ApplicationPolicy
  # Tất cả xem được ratings
  def index?   = true
  def show?    = true

  # Chỉ patient tạo rating
  def create?  = user.has_role?(:patient)

  # Chỉ admin ẩn/xóa rating
  def update?  = admin?
  def destroy? = admin?  # ← thêm space trước =

  private

  def admin? = user.has_role?(:admin) || user.has_role?(:super_admin)
end