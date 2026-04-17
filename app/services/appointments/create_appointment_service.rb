# frozen_string_literal: true

module Appointments
  class CreateAppointmentService < ApplicationService
    def initialize(params:, patient:)
      @params  = params
      @patient = patient
    end

    def call
      ActiveRecord::Base.transaction do
        slot = find_and_hold_slot
        return failure(errors: 'Slot not available') unless slot

        appointment = build_appointment(slot)
        return failure(errors: appointment.errors.full_messages) unless appointment.save

        slot.book!
        schedule_reminders(appointment)
        notify_parties(appointment)

        Rails.logger.info "[Appointment] Created ##{appointment.id} patient=#{@patient.id}"
        success(data: appointment)
      end
    rescue ActiveRecord::RecordInvalid => e
      failure(errors: e.message)
    end

    private

    def find_and_hold_slot
      slot = AppointmentSlot.lock.find_by(id: @params[:appointment_slot_id])
      return nil unless slot&.available?

      slot.hold!
      slot
    end

    def build_appointment(slot)
      Appointment.new(
        clinic_id:          slot.doctor_profile.clinic_id,
        doctor_profile_id:  slot.doctor_profile_id,
        patient_id:         @patient.id,
        appointment_slot_id: slot.id,
        room_id:            slot.room_id,
        service_catalog_id: @params[:service_catalog_id],
        scheduled_date:     slot.slot_date,
        scheduled_time:     slot.start_time,
        appointment_type:   :scheduled,
        status:             :pending,
        notes:              @params[:notes]
      )
    end

    def schedule_reminders(appointment)
      reminder_24h_at = appointment.scheduled_date.to_time +
                        appointment.scheduled_time.seconds_since_midnight.seconds - 24.hours
      reminder_2h_at  = appointment.scheduled_date.to_time +
                        appointment.scheduled_time.seconds_since_midnight.seconds - 2.hours

      AppointmentReminder24hJob.set(wait_until: reminder_24h_at).perform_later(appointment.id) if reminder_24h_at.future?
      AppointmentReminder2hJob.set(wait_until: reminder_2h_at).perform_later(appointment.id)   if reminder_2h_at.future?
    end

    def notify_parties(appointment)
      AppointmentConfirmedNotification.with(appointment:).deliver_later(appointment.patient)
    end
  end
end