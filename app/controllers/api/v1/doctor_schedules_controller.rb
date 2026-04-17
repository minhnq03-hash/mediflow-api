# frozen_string_literal: true

module Api
  module V1
    class DoctorSchedulesController < BaseController
      before_action :set_doctor_profile
      before_action :set_schedule, only: %i[update destroy]

      def index
        schedules = @doctor_profile.doctor_schedules
                                   .includes(:room)
                                   .order(:day_of_week)
        render_success(data: schedules.as_json(
          only:    %i[id day_of_week start_time end_time max_patients
                      effective_from effective_to is_active room_id],
          methods: [:day_name]
        ))
      end

      def create
        schedule = @doctor_profile.doctor_schedules.build(schedule_params)
        if schedule.save
          render_success(data: schedule.as_json(
            only:    %i[id day_of_week start_time end_time max_patients
                        effective_from effective_to is_active room_id],
            methods: [:day_name]
          ), status: :created)
        else
          render_error(errors: schedule.errors.full_messages)
        end
      end

      def update
        if @schedule.update(schedule_params)
          render_success(data: @schedule.as_json(
            only:    %i[id day_of_week start_time end_time max_patients
                        effective_from effective_to is_active room_id],
            methods: [:day_name]
          ))
        else
          render_error(errors: @schedule.errors.full_messages)
        end
      end

      def destroy
        @schedule.update!(is_active: false)
        render_success(message: 'Schedule deactivated')
      end

      private

      def set_doctor_profile
        @doctor_profile = DoctorProfile.find(params[:doctor_profile_id])
      end

      def set_schedule
        @schedule = @doctor_profile.doctor_schedules.find(params[:id])
      end

      def schedule_params
        params.require(:doctor_schedule).permit(
          :day_of_week, :start_time, :end_time,
          :max_patients, :effective_from, :effective_to,
          :is_active, :room_id
        )
      end
    end
  end
end