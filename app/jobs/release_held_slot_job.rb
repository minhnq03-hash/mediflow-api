# frozen_string_literal: true

class ReleaseHeldSlotJob < ApplicationJob
  queue_as :default

  def perform(slot_id)
    slot = AppointmentSlot.find_by(id: slot_id)
    return unless slot&.status_held?
    return unless slot.held_until&.past?

    slot.release!
    Rails.logger.info "[ReleaseHeldSlot] Released slot=#{slot_id}"
  end
end