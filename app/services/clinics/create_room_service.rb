# frozen_string_literal: true

module Clinics
  class CreateRoomService < ApplicationService
    def initialize(clinic:, params:)
      @clinic = clinic
      @params = params
    end

    def call
      room = @clinic.rooms.build(@params)
      return failure(errors: room.errors.full_messages) unless room.save

      success(data: room)
    rescue StandardError => e
      Rails.logger.error "[CreateRoom] Failed: #{e.message}"
      failure(errors: [e.message])
    end
  end
end