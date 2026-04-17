# frozen_string_literal: true

module Doctors
  class CreateRatingService < ApplicationService
    def initialize(patient:, appointment_id:, rating:, comment: nil)
      @patient        = patient
      @appointment_id = appointment_id
      @rating         = rating
      @comment        = comment
    end

    def call
      appointment = Appointment.find_by(id: @appointment_id)
      return failure(errors: 'Appointment not found') unless appointment
      return failure(errors: 'Not your appointment') unless appointment.patient_id == @patient.id
      return failure(errors: 'Appointment not completed') unless appointment.status_completed?
      return failure(errors: 'Already rated this appointment') if DoctorRating.exists?(appointment_id: @appointment_id)

      rating = DoctorRating.new(
        doctor_profile: appointment.doctor_profile,
        patient:        @patient,
        appointment:    appointment,
        rating:         @rating,
        comment:        @comment,
        status:         :published
      )

      return failure(errors: rating.errors.full_messages) unless rating.save

      Rails.logger.info "[Rating] Patient=#{@patient.id} rated Doctor=#{appointment.doctor_profile_id} #{@rating}★"
      success(data: rating)
    end
  end
end