# frozen_string_literal: true

module Appointments
  class CreateWalkinService < ApplicationService
    def initialize(params:, created_by:)
      @params      = params
      @created_by  = created_by
    end

    def call
      ActiveRecord::Base.transaction do
        appointment = build_walkin
        return failure(errors: appointment.errors.full_messages) unless appointment.save

        queue_number = assign_queue_number(appointment)
        Rails.logger.info "[WalkIn] Created ##{appointment.id} queue=#{queue_number}"
        success(data: appointment)
      end
    end

    private

    def build_walkin
      Appointment.new(
        clinic_id:         @params[:clinic_id],
        doctor_profile_id: @params[:doctor_profile_id],
        patient_id:        @params[:patient_id],
        room_id:           @params[:room_id],
        service_catalog_id:@params[:service_catalog_id],
        scheduled_date:    Date.current,
        scheduled_time:    Time.current,
        appointment_type:  :walk_in,
        status:            :confirmed,
        notes:             @params[:notes]
      )
    end

    def assign_queue_number(appointment)
      last_queue = Appointment
                     .where(clinic_id: appointment.clinic_id, scheduled_date: Date.current)
                     .maximum(:queue_number).to_i
      number = last_queue + 1
      appointment.update_column(:queue_number, number)
      number
    end
  end
end