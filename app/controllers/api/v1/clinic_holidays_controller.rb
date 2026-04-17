# frozen_string_literal: true

module Api
  module V1
    class ClinicHolidaysController < BaseController
      before_action :set_clinic
      before_action :set_holiday, only: %i[update destroy]

      def index
        holidays = @clinic.clinic_holidays.upcoming
        render_success(data: ClinicHolidaySerializer.render_as_hash(holidays))
      end

      def create
        holiday = @clinic.clinic_holidays.build(holiday_params)
        if holiday.save
          render_success(data: ClinicHolidaySerializer.render_as_hash(holiday), status: :created)
        else
          render_error(errors: holiday.errors.full_messages)
        end
      end

      def update
        if @holiday.update(holiday_params)
          render_success(data: ClinicHolidaySerializer.render_as_hash(@holiday))
        else
          render_error(errors: @holiday.errors.full_messages)
        end
      end

      def destroy
        @holiday.soft_delete!
        render_success(message: 'Holiday deleted')
      rescue StandardError => e
        render_error(errors: [e.message], status: :unprocessable_entity)
      end

      private

      def set_clinic  = @clinic  = Clinic.find(params[:clinic_id])
      def set_holiday = @holiday = @clinic.clinic_holidays.not_deleted.find(params[:id])

      def holiday_params
        params.require(:clinic_holiday).permit(:name, :date, :recurring, :holiday_type, :notes)
      end
    end
  end
end