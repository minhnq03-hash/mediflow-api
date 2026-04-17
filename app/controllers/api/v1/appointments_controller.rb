# frozen_string_literal: true

module Api
  module V1
    class AppointmentsController < BaseController
      before_action :set_appointment, only: %i[show confirm cancel reschedule checkin]

      def index
        result = Appointments::ListAppointmentsService.call(
          scope: policy_scope(Appointment).ordered,
          params: params
        )
      
        render_success(
          data: AppointmentSerializer.render_as_hash(result[:appointments]),
          meta: result[:meta]
        )
      end

      def show
        authorize @appointment
        render_success(data: AppointmentSerializer.render_as_hash(@appointment))
      end

      def create
        result = Appointments::CreateAppointmentService.call(
          params:  appointment_params,
          patient: current_user
        )
        result.success? ? render_success(data: AppointmentSerializer.render_as_hash(result.data), status: :created)
                        : render_error(errors: result.errors)
      end

      def walkin
        authorize Appointment, :create_walkin?
        result = Appointments::CreateWalkinService.call(
          params:      appointment_params,
          created_by:  current_user
        )
        result.success? ? render_success(data: AppointmentSerializer.render_as_hash(result.data), status: :created)
                        : render_error(errors: result.errors)
      end

      def confirm
        authorize @appointment
        result = Appointments::ConfirmAppointmentService.call(appointment: @appointment)
        result.success? ? render_success(data: AppointmentSerializer.render_as_hash(result.data))
                        : render_error(errors: result.errors)
      end

      def cancel
        authorize @appointment
        result = Appointments::CancelAppointmentService.call(
          appointment:  @appointment,
          cancelled_by: current_user,
          reason:       params[:reason]
        )
        result.success? ? render_success(message: 'Appointment cancelled')
                        : render_error(errors: result.errors)
      end

      def reschedule
        authorize @appointment
        result = Appointments::RescheduleAppointmentService.call(
          appointment: @appointment,
          params: reschedule_params
        )
      
        result.success? ? render_success(data: AppointmentSerializer.render_as_hash(result.data))
                        : render_error(errors: result.errors)
      end

      def checkin
        authorize @appointment
        @appointment.update!(checked_in_at: Time.current, status: :in_progress)
        queue = assign_queue_number
        render_success(data: { queue_number: queue })
      end

      private

      def set_appointment = @appointment = Appointment.find(params[:id])

      def assign_queue_number
        last = Appointment.where(clinic_id: @appointment.clinic_id, scheduled_date: Date.current)
                          .maximum(:queue_number).to_i
        @appointment.update_column(:queue_number, last + 1)
        last + 1
      end

      def appointment_params
        params.require(:appointment).permit(
          :appointment_slot_id, :doctor_profile_id, :patient_id,
          :clinic_id, :room_id, :service_catalog_id, :notes
        )
      end

      def reschedule_params
        params.require(:appointment).permit(
          :new_slot_id,
          :service_catalog_id,
          :notes
        )
      end
    end
  end
end