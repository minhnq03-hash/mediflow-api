# frozen_string_literal: true

module Api
  module V1
    class AppointmentSlotsController < BaseController
      def index
        slots = AppointmentSlot
                  .for_doctor(params[:doctor_profile_id])
                  .for_date(params[:date])
                  .available
                  .order(:start_time)
        render_success(data: AppointmentSlotSerializer.render_as_hash(slots))
      end
    end
  end
end