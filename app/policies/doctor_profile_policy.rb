# frozen_string_literal: true

class DoctorProfilePolicy < ApplicationPolicy
  # Mọi người đã login đều xem được list doctors
  def index?  = true
  def show?   = true

  # Chỉ admin/super_admin tạo/sửa doctor profile
  def create? = admin?
  def update? = admin? || owner?

  class Scope < ApplicationPolicy::Scope
    def resolve
      if user.has_role?(:super_admin)
        scope.all
      elsif user.has_role?(:admin)
        scope.where(clinic_id: user.clinic_id)
      elsif user.has_role?(:patient)
        # ✅ Patient xem active doctors từ tất cả clinics
        scope.status_active
      else
        # doctor, nurse, receptionist → active trong clinic của mình
        scope.where(clinic_id: user.clinic_id).status_active
      end
    end
  end

  private

  def admin? = user.has_role?(:admin) || user.has_role?(:super_admin)
  def owner? = record.user_id == user.id
end