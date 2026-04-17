# frozen_string_literal: true

module Clinics
  class UpsertWorkingHoursService < ApplicationService
    def initialize(clinic:, working_hours_params:)
      @clinic = clinic
      @params = working_hours_params
    end

    def call
      results = @params.map { |wh_params| upsert_day(wh_params) }
      errors  = results.flat_map { |r| r.errors }
      return failure(errors:) if errors.any?

      success(data: @clinic.clinic_working_hours.ordered)
    end

    private

    def upsert_day(params)
      wh = @clinic.clinic_working_hours.find_or_initialize_by(day_of_week: params[:day_of_week])
      if wh.update(params)
        success(data: wh)
      else
        failure(errors: wh.errors.full_messages)
      end
    end
  end
end