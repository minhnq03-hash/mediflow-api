# frozen_string_literal: true

module Api
  module V1
    class ServiceCatalogsController < BaseController
      before_action :set_clinic
      before_action :set_service, only: %i[show update destroy]

      def index
        services = @clinic.service_catalogs.not_deleted
      
        # ✅ Admin thấy tất cả, role khác chỉ thấy active
        services = if current_user.has_role?(:admin) || current_user.has_role?(:super_admin)
                     services
                   else
                     services.status_active
                   end
      
        services = services.where(status: params[:status])    if params[:status].present?
        services = services.by_dept(params[:department_id])   if params[:department_id].present?
        services = services.ordered
      
        render_success(data: ServiceCatalogSerializer.render_as_hash(services))
      end

      def show
        render_success(data: ServiceCatalogSerializer.render_as_hash(@service))
      end

      def create
        service = @clinic.service_catalogs.build(service_params)
        if service.save
          render_success(data: ServiceCatalogSerializer.render_as_hash(service), status: :created)
        else
          render_error(errors: service.errors.full_messages)
        end
      end

      def update
        if @service.update(service_params)
          render_success(data: ServiceCatalogSerializer.render_as_hash(@service))
        else
          render_error(errors: @service.errors.full_messages)
        end
      end

      def destroy
        @service.soft_delete!
        render_success(message: 'Service deleted')
      rescue StandardError => e
        render_error(errors: [e.message], status: :unprocessable_entity)
      end

      private

      def set_clinic  = @clinic  = Clinic.find(params[:clinic_id])
      def set_service = @service = @clinic.service_catalogs.not_deleted.find(params[:id])

      def service_params
        params.require(:service_catalog).permit(:name, :description, :base_price, :duration, :status, :department_id)
      end
    end
  end
end