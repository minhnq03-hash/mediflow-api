# frozen_string_literal: true

module Api
  module V1
    class RoomsController < BaseController
      before_action :set_clinic
      before_action :set_room, only: %i[show update destroy]

      def index
        rooms = @clinic.rooms.not_deleted.ordered
        render_success(data: RoomSerializer.render_as_hash(rooms))
      end

      def show
        render_success(data: RoomSerializer.render_as_hash(@room))
      end

      def create
        result = Clinics::CreateRoomService.call(clinic: @clinic, params: room_params)
        result.success? ? render_success(data: RoomSerializer.render_as_hash(result.data), status: :created)
                        : render_error(errors: result.errors)
      end

      def update
        if @room.update(room_params)
          render_success(data: RoomSerializer.render_as_hash(@room))
        else
          render_error(errors: @room.errors.full_messages)
        end
      end

      def destroy
        @room.soft_delete!
        render_success(message: 'Room deleted')
      rescue StandardError => e
        render_error(errors: [e.message], status: :unprocessable_entity)
      end

      private

      def set_clinic  = @clinic = Clinic.find(params[:clinic_id])
      def set_room    = @room   = @clinic.rooms.not_deleted.find(params[:id])
      def room_params = params.require(:room).permit(:name, :room_type, :status, :notes)
    end
  end
end