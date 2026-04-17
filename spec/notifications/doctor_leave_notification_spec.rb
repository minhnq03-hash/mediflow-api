# frozen_string_literal: true

require 'rails_helper'

RSpec.describe DoctorLeaveNotification do
  let(:clinic)         { create(:clinic) }
  let(:doctor_profile) { create(:doctor_profile, clinic:) }
  let(:patient)        { create(:user) }
  let(:appointment) do
    create(:appointment,
      clinic:,
      doctor_profile:,
      patient:,
      scheduled_date: Date.current + 3.days
    )
  end
  let(:leave) { create(:leave_request, doctor_profile:) }

  describe '#message' do
    # ✅ noticed v1.x: dùng .with() để tạo notification với params
    let(:notification) do
      notif = described_class.new
      # noticed v1 store params trong @params hash
      notif.instance_variable_set(:@params, { appointment:, leave: })
      notif
    end

    it 'trả về message chứa ngày appointment' do
      expected_date = appointment.scheduled_date.strftime('%d/%m/%Y')
      expect(notification.message).to include(expected_date)
    end

    it 'trả về message đúng format' do
      expect(notification.message).to include("cancelled due to doctor's leave")
    end
  end
end