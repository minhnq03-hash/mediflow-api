# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Appointment, type: :model do
  let(:clinic)         { create(:clinic) }
  let(:doctor_profile) { create(:doctor_profile) }
  let(:patient)        { create(:user) }
  let(:slot)           { create(:appointment_slot) }

  describe 'associations' do
    it { is_expected.to belong_to(:clinic) }
    it { is_expected.to belong_to(:doctor_profile) }
    it { is_expected.to belong_to(:patient).class_name('User') }
    it { is_expected.to belong_to(:appointment_slot).optional }
    it { is_expected.to belong_to(:room).optional }
  end

  describe 'validations' do
    it { is_expected.to validate_presence_of(:scheduled_date) }
    it { is_expected.to validate_presence_of(:scheduled_time) }

    context 'scheduled_in_future' do
      it 'invalid khi scheduled_time < 2h từ hiện tại' do
        appt = build(:appointment,
          scheduled_date: Date.current,
          scheduled_time: 1.hour.from_now.strftime('%H:%M')
        )
        expect(appt).not_to be_valid
        expect(appt.errors[:scheduled_date]).to be_present
      end

      it 'valid khi scheduled_time > 2h từ hiện tại' do
        appt = build(:appointment,
          scheduled_date: Date.current + 1.day,
          scheduled_time: '09:00'
        )
        expect(appt).to be_valid
      end

      it 'valid khi scheduled_time đúng 2h + 1 phút từ bây giờ' do
        future_time = 2.hours.from_now.in_time_zone + 1.minute
        appt = build(:appointment,
          scheduled_date: future_time.to_date,
          scheduled_time: future_time.strftime('%H:%M')
        )
        expect(appt).to be_valid
      end

      it 'chỉ validate scheduled, bỏ qua walk_in' do
        appt = build(:appointment,
          appointment_type: :walk_in,
          scheduled_date:   Date.current,
          scheduled_time:   Time.current.strftime('%H:%M'),
          status:           :confirmed
        )
        appt.valid?
        expect(appt.errors[:scheduled_date]).to be_empty
      end
    end

    context 'patient_no_double_booking' do
      before do
        create(:appointment,
          patient:,
          clinic:,
          doctor_profile:,
          scheduled_date: Date.current + 1.day,
          scheduled_time: '09:00',
          status:         :confirmed
        )
      end

      it 'invalid khi patient đã có appointment cùng giờ' do
        dup = build(:appointment,
          patient:,
          clinic:,
          doctor_profile:,
          scheduled_date: Date.current + 1.day,
          scheduled_time: '09:00'
        )
        expect(dup).not_to be_valid
        expect(dup.errors[:base]).to be_present
      end

      it 'valid khi đặt giờ khác' do
        diff = build(:appointment,
          patient:,
          clinic:,
          doctor_profile:,
          scheduled_date: Date.current + 1.day,
          scheduled_time: '10:00'
        )
        diff.valid?
        expect(diff.errors[:base]).to be_empty
      end

      it 'valid khi appointment cùng giờ đã cancelled' do
        # Tạo cancelled appointment bypass validation
        cancelled = build(:appointment,
          patient:,
          clinic:,
          doctor_profile:,
          scheduled_date: Date.current + 2.days,
          scheduled_time: '11:00',
          status:         :cancelled
        )
        cancelled.save(validate: false)

        # Đặt lịch cùng giờ với cancelled → valid
        new_appt = build(:appointment,
          patient:,
          clinic:,
          doctor_profile:,
          scheduled_date: Date.current + 2.days,
          scheduled_time: '11:00'
        )
        new_appt.valid?
        expect(new_appt.errors[:base]).to be_empty
      end
    end

    context 'patient_not_flagged' do
      let(:flagged_patient) { create(:user, is_flagged: true) }

      it 'invalid khi patient bị flagged' do
        appt = build(:appointment, patient: flagged_patient)
        expect(appt).not_to be_valid
        expect(appt.errors[:base]).to include(/flagged/)
      end

      it 'valid khi patient không bị flagged' do
        appt = build(:appointment, patient:)
        appt.valid?
        expect(appt.errors[:base]).not_to include(/flagged/)
      end
    end
  end

  describe 'scopes' do
    describe '.today' do
      it 'chỉ trả về appointment hôm nay' do
        today    = create(:appointment,
          scheduled_date: Date.current,
          scheduled_time: 3.hours.from_now.strftime('%H:%M')
        )
        tomorrow = create(:appointment, scheduled_date: Date.current + 1.day)

        expect(described_class.today).to     include(today)
        expect(described_class.today).not_to include(tomorrow)
      end
    end

    describe '.for_doctor' do
      it 'filter theo doctor' do
        mine   = create(:appointment, doctor_profile:)
        others = create(:appointment)

        expect(described_class.for_doctor(doctor_profile.id)).to     include(mine)
        expect(described_class.for_doctor(doctor_profile.id)).not_to include(others)
      end
    end
  end

  describe 'after_update handle_slot_on_cancel' do
    let!(:appointment) { create(:appointment, :confirmed, appointment_slot: slot) }

    context 'khi status chuyển sang cancelled' do
      before { slot.book! }

      it 'decrement booked_count của slot' do
        expect {
          appointment.update!(status: :cancelled, cancel_reason: 'test')
        }.to change { slot.reload.booked_count }.by(-1)
      end

      it 'release slot về available' do
        appointment.update!(status: :cancelled, cancel_reason: 'test')
        expect(slot.reload.status).to eq('available')
      end
    end

    context 'khi status chuyển sang no_show' do
      before { slot.book! }

      it 'decrement booked_count' do
        expect {
          appointment.update!(status: :no_show)
        }.to change { slot.reload.booked_count }.by(-1)
      end
    end
  end
end