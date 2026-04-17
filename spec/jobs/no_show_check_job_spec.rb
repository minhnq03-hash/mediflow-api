# frozen_string_literal: true

require 'rails_helper'

RSpec.describe NoShowCheckJob, type: :job do
  describe '#perform' do
    # ✅ Dùng insert_all bypass validation để tạo appointment trong quá khứ
    context 'khi appointment confirmed và quá 30 phút không check-in' do
      let!(:no_show_appt) do
        appt = build(:appointment, :confirmed,
          scheduled_date: Date.current,
          scheduled_time: '08:00',
          checked_in_at:  nil
        )
        # Bypass validation bằng save với validate: false
        appt.save(validate: false)
        appt
      end

      before do
        # Override scheduled_time để giả lập 31 phút trước
        no_show_appt.update_column(:scheduled_time, 31.minutes.ago.strftime('%H:%M:%S'))
      end

      it 'đổi status thành no_show' do
        described_class.perform_now
        expect(no_show_appt.reload.status).to eq('no_show')
      end
    end

    context 'khi appointment đã check-in' do
      let!(:checked_in) do
        appt = build(:appointment, :confirmed,
          scheduled_date: Date.current,
          scheduled_time: '08:00',
          checked_in_at:  Time.current
        )
        appt.save(validate: false)
        appt.update_column(:scheduled_time, 31.minutes.ago.strftime('%H:%M:%S'))
        appt
      end

      it 'không đổi status' do
        described_class.perform_now
        expect(checked_in.reload.status).to eq('confirmed')
      end
    end

    context 'khi appointment chưa quá 30 phút' do
      let!(:recent_appt) do
        appt = build(:appointment, :confirmed,
          scheduled_date: Date.current,
          scheduled_time: '08:00',
          checked_in_at:  nil
        )
        appt.save(validate: false)
        appt.update_column(:scheduled_time, 10.minutes.ago.strftime('%H:%M:%S'))
        appt
      end

      it 'không đổi status' do
        described_class.perform_now
        expect(recent_appt.reload.status).to eq('confirmed')
      end
    end
  end
end