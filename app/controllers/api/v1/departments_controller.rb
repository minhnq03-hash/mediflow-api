# frozen_string_literal: true

module Api
  module V1
    class DepartmentsController < BaseController
      before_action :set_clinic
      before_action :set_department, only: %i[show update destroy]

      # GET /api/v1/clinics/:clinic_id/departments
      def index
        departments = @clinic.departments
                             .not_deleted
                             .ordered
                             .includes(:doctor_profiles)

        render_success(
          data: DepartmentSerializer.render_as_hash(departments)
        )
      end

      # GET /api/v1/clinics/:clinic_id/departments/:id
      def show
        render_success(
          data: DepartmentSerializer.render_as_hash(@department, view: :detailed)
        )
      end

      # POST /api/v1/clinics/:clinic_id/departments
      def create
        authorize Department

        department = @clinic.departments.new(department_params)

        if department.save
          render_success(
            data: DepartmentSerializer.render_as_hash(department),
            message: 'Department created successfully',
            status: :created
          )
        else
          render_error(errors: department.errors.full_messages)
        end
      end

      # PATCH /api/v1/clinics/:clinic_id/departments/:id
      def update
        authorize @department

        if @department.update(department_params)
          render_success(
            data: DepartmentSerializer.render_as_hash(@department),
            message: 'Department updated successfully'
          )
        else
          render_error(errors: @department.errors.full_messages)
        end
      end

      # DELETE /api/v1/clinics/:clinic_id/departments/:id
      def destroy
        authorize @department
        @department.soft_delete!
        render_success(message: 'Department deleted successfully')
      end

      private

      def set_clinic
        @clinic = Clinic.not_deleted.find(params[:clinic_id])
      end

      def set_department
        @department = @clinic.departments.not_deleted.find(params[:id])
      end

      def department_params
        params.require(:department).permit(:name, :code, :description, :status)
      end
    end
  end
end