# frozen_string_literal: true

class AppointmentPolicy < ApplicationPolicy
  def index?         = staff_or_patient?
  def show?          = owner_or_staff?
  def create?        = patient?
  def create_walkin? = receptionist_or_admin?
  def confirm?       = receptionist_or_admin?
  def cancel?        = owner_or_staff?
  def reschedule?    = owner_or_staff?
  def checkin?       = receptionist_or_admin?

  class Scope < ApplicationPolicy::Scope
    def resolve
      if user.has_role?(:super_admin)
        scope.all
      elsif user.has_role?(:admin) || user.has_role?(:receptionist)
        scope.for_clinic(user.clinic_id)
      elsif user.has_role?(:doctor)
        scope.for_doctor(user.doctor_profile&.id)
      else
        scope.for_patient(user.id)
      end
    end
  end

  private

  def owner_or_staff?        = record.patient_id == user.id || staff?
  def staff_or_patient?      = staff? || patient?
  def patient?               = user.has_role?(:patient)
  def staff?                 = receptionist_or_admin? || user.has_role?(:doctor) || user.has_role?(:nurse)
  def receptionist_or_admin? = user.has_role?(:receptionist) || user.has_role?(:admin) || user.has_role?(:super_admin)
end