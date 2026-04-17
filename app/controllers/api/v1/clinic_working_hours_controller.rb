# frozen_string_literal: true

module Api
  module V1
    class ClinicWorkingHoursController < BaseController
      before_action :set_clinic

      def index
        hours = @clinic.clinic_working_hours.ordered
        render_success(data: ClinicWorkingHourSerializer.render_as_hash(hours))
      end

      def upsert
        result = Clinics::UpsertWorkingHoursService.call(
          clinic: @clinic,
          working_hours_params: working_hours_params
        )
        result.success? ? render_success(data: ClinicWorkingHourSerializer.render_as_hash(result.data))
                        : render_error(errors: result.errors)
      end

      private

      def set_clinic = @clinic = Clinic.find(params[:clinic_id])

      def working_hours_params
        params.require(:working_hours).map do |wh|
          wh.permit(:day_of_week, :open_time, :close_time, :slot_duration, :max_per_slot, :is_open)
        end
      end
    end
  end
end