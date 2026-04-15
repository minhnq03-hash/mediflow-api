# frozen_string_literal: true

module Api
  module V1
    class ClinicsController < BaseController
      before_action :set_clinic, only: %i[show update destroy]

      # GET /api/v1/clinics
      def index
        authorize Clinic

        clinics = policy_scope(Clinic)
                  .not_deleted
                  .ordered

        clinics = clinics.search_by_name(params[:q]) if params[:q].present?
        clinics = clinics.where(status: params[:status]) if params[:status].present?

        render_paginated(clinics, serializer: ClinicSerializer)
      end

      # GET /api/v1/clinics/:id
      def show
        authorize @clinic

        render_success(
          data: ClinicSerializer.render_as_hash(@clinic, view: :detailed)
        )
      end

      # POST /api/v1/clinics
      def create
        authorize Clinic

        clinic = Clinic.new(clinic_params)

        if clinic.save
          Rails.logger.info "[Clinic] Created: #{clinic.id} by User: #{current_user.id}"
          render_success(
            data: ClinicSerializer.render_as_hash(clinic),
            message: 'Clinic created successfully',
            status: :created
          )
        else
          render_error(errors: clinic.errors.full_messages)
        end
      end

      # PATCH /api/v1/clinics/:id
      def update
        authorize @clinic

        if @clinic.update(clinic_params)
          Rails.logger.info "[Clinic] Updated: #{@clinic.id} by User: #{current_user.id}"
          render_success(
            data: ClinicSerializer.render_as_hash(@clinic),
            message: 'Clinic updated successfully'
          )
        else
          render_error(errors: @clinic.errors.full_messages)
        end
      end

      # DELETE /api/v1/clinics/:id
      def destroy
        authorize @clinic

        @clinic.soft_delete!
        Rails.logger.info "[Clinic] Deleted: #{@clinic.id} by User: #{current_user.id}"
        render_success(message: 'Clinic deleted successfully')
      end

      private

      def set_clinic
        @clinic = Clinic.not_deleted.find(params[:id])
      end

      def clinic_params
        params.require(:clinic).permit(
          :name,
          :phone,
          :email,
          :address,
          :city,
          :description,
          :status,
          settings: {}
        )
      end
    end
  end
end