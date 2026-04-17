# frozen_string_literal: true

require 'rails_helper'

RSpec.describe GenerateSlotsJob, type: :job do
  let(:clinic)         { create(:clinic) }
  let(:doctor_profile) { create(:doctor_profile, clinic:) }

  # ✅ Phải tạo ClinicWorkingHour trước để pass validation within_clinic_working_hours
  let!(:working_hour) do
    create(:clinic_working_hour,
      clinic:,
      day_of_week:   1,
      open_time:     '08:00',
      close_time:    '17:00',
      is_open:       true,
      slot_duration: 30
    )
  end

  let!(:schedule) do
    create(:doctor_schedule,
      doctor_profile:,
      day_of_week:    1,
      start_time:     '08:00',
      end_time:       '17:00',
      is_active:      true,
      effective_from: Date.current
    )
  end

  describe '#perform' do
    it 'gọi GenerateSlotsService cho mỗi active doctor' do
      allow(Doctors::GenerateSlotsService).to receive(:call).and_return(
        instance_double(ApplicationService::Result, success?: true, errors: [])
      )

      described_class.perform_now(days_ahead: 1)

      expect(Doctors::GenerateSlotsService).to have_received(:call)
        .with(hash_including(doctor_profile:))
    end
  end
end