# frozen_string_literal: true

class AppointmentSlot < ApplicationRecord
  belongs_to :doctor_profile
  belongs_to :room, optional: true
  has_many   :appointments

  enum :status, {
    available: 'available',
    held:      'held',
    booked:    'booked',
    blocked:   'blocked'
  }, prefix: true

  validates :slot_date,    presence: true
  validates :start_time,   presence: true
  validates :end_time,     presence: true
  validates :max_capacity, numericality: { greater_than: 0 }

  scope :for_date,     ->(date) { where(slot_date: date) }
  scope :for_doctor,   ->(id)   { where(doctor_profile_id: id) }
  scope :available, -> {
    status_available
      .where('booked_count < max_capacity')
      .where(
        'slot_date > ? OR (slot_date = ? AND start_time > ?)',
        Date.current,
        Date.current,
        2.hours.from_now.utc.strftime('%H:%M:%S')
      )
  }
  scope :upcoming,     -> { where('slot_date >= ?', Date.current) }
  scope :expired_held, -> { status_held.where('held_until < ?', Time.current) }

  def available?   = status_available? && booked_count < max_capacity
  def full?        = booked_count >= max_capacity
  def remaining    = max_capacity - booked_count

  def hold!(duration: 10.minutes)
    update!(status: :held, held_until: duration.from_now)
  end

  def release!
    update!(status: :available, held_until: nil, booked_count: 0)
  end

  def book!
    with_lock do
      raise 'Slot not available' unless available? || status_held?
      increment!(:booked_count)
      update!(status: :booked) if full?
    end
  end
end