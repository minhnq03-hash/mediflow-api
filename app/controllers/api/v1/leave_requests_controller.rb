# frozen_string_literal: true

module Api
  module V1
    class LeaveRequestsController < BaseController
      before_action :set_leave, only: %i[show approve reject]

      def index
        leaves = LeaveRequest.joins(:doctor_profile)
                             .where(doctor_profiles: { clinic_id: current_user.clinic_id })
                             .order(created_at: :desc)
        render_success(data: LeaveRequestSerializer.render_as_hash(leaves))
      end

      def create
        result = Doctors::CreateLeaveRequestService.call(
          doctor_profile: current_user.doctor_profile,
          params:         leave_params
        )
        result.success? ? render_success(data: LeaveRequestSerializer.render_as_hash(result.data), status: :created)
                        : render_error(errors: result.errors)
      end

      def show
        render_success(data: LeaveRequestSerializer.render_as_hash(@leave))
      end

      def approve
        result = Doctors::ApproveLeaveRequestService.call(
          leave_request: @leave,
          admin:         current_user,
          note:          params[:admin_note]
        )
        result.success? ? render_success(data: LeaveRequestSerializer.render_as_hash(result.data))
                        : render_error(errors: result.errors)
      end

      def reject
        @leave.update!(status: :rejected, approved_by: current_user, admin_note: params[:admin_note])
        render_success(message: 'Leave request rejected')
      end

      private

      def set_leave   = @leave = LeaveRequest.find(params[:id])
      def leave_params = params.require(:leave_request).permit(:start_date, :end_date, :reason)
    end
  end
end