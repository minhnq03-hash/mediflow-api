# frozen_string_literal: true

require 'rails_helper'

RSpec.describe ReleaseHeldSlotJob, type: :job do
  describe '#perform' do
    context 'khi slot đang held và đã hết thời gian' do
      let(:slot) { create(:appointment_slot, status: :held, held_until: 1.minute.ago) }

      it 'release slot' do
        described_class.perform_now(slot.id)
        expect(slot.reload.status).to eq('available')
      end
    end

    context 'khi slot đang held nhưng chưa hết thời gian' do
      let(:slot) { create(:appointment_slot, :held) }

      it 'không release slot' do
        described_class.perform_now(slot.id)
        expect(slot.reload.status).to eq('held')
      end
    end

    context 'khi slot không phải held' do
      let(:slot) { create(:appointment_slot, status: :available) }

      it 'không làm gì' do
        expect { described_class.perform_now(slot.id) }
          .not_to change { slot.reload.status }
      end
    end

    context 'khi slot không tồn tại' do
      it 'không raise error' do
        expect { described_class.perform_now(99_999) }.not_to raise_error
      end
    end
  end
end