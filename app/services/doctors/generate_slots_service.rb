# frozen_string_literal: true

module Doctors
  class GenerateSlotsService < ApplicationService
    def initialize(doctor_profile:, date:)
      @doctor  = doctor_profile
      @date    = date.to_date
      @clinic  = doctor_profile.clinic
    end

    def call
      return failure(errors: 'Clinic closed on this day')   if clinic_closed?
      return failure(errors: 'Holiday')                     if holiday?
      return failure(errors: 'No schedule for this day')    unless schedule
      return failure(errors: 'Doctor on approved leave')    if on_leave?

      slots = generate_slots
      success(data: slots)
    end

    private

    def clinic_closed?
      wh = @clinic.clinic_working_hours.find_by(day_of_week: @date.wday)
      wh.nil? || !wh.is_open
    end

    def holiday?
      ClinicHoliday.holiday_on?(@date, @clinic.id)
    end

    def schedule
      @schedule ||= @doctor.doctor_schedules.current.find_by(day_of_week: @date.wday)
    end

    def on_leave?
      @doctor.leave_requests.approved.for_date_range(@date, @date).exists?
    end

    def generate_slots
      wh          = @clinic.clinic_working_hours.find_by(day_of_week: @date.wday)
      duration    = wh.slot_duration
      current     = schedule.start_time
      created     = []

      while current < schedule.end_time
        slot_end = [current + duration.minutes, schedule.end_time].min

        slot = AppointmentSlot.find_or_create_by!(
          doctor_profile_id: @doctor.id,
          slot_date:         @date,
          start_time:        current
        ) do |s|
          s.end_time     = slot_end
          s.room_id      = schedule.room_id
          s.max_capacity = wh.max_per_slot
          s.status       = :available
        end

        created << slot
        current += duration.minutes
      end

      created
    end
  end
end