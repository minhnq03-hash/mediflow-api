# frozen_string_literal: true

require 'rails_helper'

RSpec.describe AppointmentConfirmedNotification do
  let(:clinic)         { create(:clinic) }
  let(:doctor_profile) { create(:doctor_profile, clinic:) }
  let(:patient)        { create(:user) }
  let(:appointment) do
    create(:appointment,
      clinic:,
      doctor_profile:,
      patient:,
      scheduled_date: Date.current + 3.days,
      scheduled_time: '09:00'
    )
  end

  describe '#message' do
    # ✅ noticed v1.x: set @params trực tiếp
    let(:notification) do
      notif = described_class.new
      notif.instance_variable_set(:@params, { appointment: })
      notif
    end

    it 'trả về message chứa ngày appointment' do
      expected_date = appointment.scheduled_date.strftime('%d/%m/%Y')
      expect(notification.message).to include(expected_date)
    end

    it 'trả về message chứa giờ appointment' do
      expect(notification.message).to include('09:00')
    end

    it 'trả về message đúng format' do
      expect(notification.message).to include('confirmed')
    end
  end
end