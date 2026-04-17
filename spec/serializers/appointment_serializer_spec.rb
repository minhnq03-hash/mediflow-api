# frozen_string_literal: true

require 'rails_helper'

RSpec.describe AppointmentSerializer do
  let(:appointment) { create(:appointment) }

  subject(:result) { described_class.render_as_hash(appointment) }

  it 'includes required fields' do
    expect(result).to include(
      id:               appointment.id,
      clinic_id:        appointment.clinic_id,
      doctor_profile_id:appointment.doctor_profile_id,
      patient_id:       appointment.patient_id,
      scheduled_date:   appointment.scheduled_date,
      scheduled_time:   appointment.scheduled_time,
      status:           appointment.status,
      appointment_type: appointment.appointment_type,
      queue_number:     appointment.queue_number,
      is_flagged:       appointment.is_flagged
    )
  end
end