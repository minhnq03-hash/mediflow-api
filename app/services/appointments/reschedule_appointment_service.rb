# frozen_string_literal: true

module Appointments
  class RescheduleAppointmentService < ApplicationService
    def initialize(appointment:, params:)
      @appointment = appointment
      @params = params
      @new_slot_id = params[:new_slot_id]
    end

    def call
      ActiveRecord::Base.transaction do
        new_slot = AppointmentSlot.lock.find_by(id: @new_slot_id)
        return failure(errors: 'New slot not available') unless new_slot&.available?

        old_slot = @appointment.appointment_slot
        new_slot.hold!

        update_attrs = {
          appointment_slot_id: new_slot.id,
          scheduled_date: new_slot.slot_date,
          scheduled_time: new_slot.start_time,
          room_id: new_slot.room_id,
          status: :pending
        }

        update_attrs[:service_catalog_id] =
          if @params.key?(:service_catalog_id)
            @params[:service_catalog_id]
          else
            @appointment.service_catalog_id
          end

        update_attrs[:notes] =
          if @params.key?(:notes)
            @params[:notes]
          else
            @appointment.notes
          end

        @appointment.update!(update_attrs)

        old_slot&.with_lock do
          old_slot.decrement!(:booked_count)
          old_slot.release!
        end

        new_slot.book!

        Rails.logger.info "[Appointment] Rescheduled ##{@appointment.id} to slot=#{new_slot.id}"
        success(data: @appointment)
      end
    end
  end
end