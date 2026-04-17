# frozen_string_literal: true

require 'rails_helper'

RSpec.describe ApplicationJob, type: :job do
  # Tạo concrete job class để test around_perform callback
  let(:test_job_class) do
    Class.new(described_class) do
      def self.name
        'TestJob'
      end

      def perform
        # no-op mặc định, override trong từng test
      end
    end
  end

  # ─── Kế thừa & config ──────────────────────────────────────────────
  describe 'class configuration' do
    it 'kế thừa ActiveJob::Base' do
      expect(described_class.superclass).to eq(ActiveJob::Base)
    end

    it 'dùng queue :default' do
      expect(described_class.queue_name).to eq('default')
    end
  end

  # ─── around_perform callback ───────────────────────────────────────
  describe 'around_perform' do
    before do
      allow(Rails.logger).to receive(:info)
      allow(Rails.logger).to receive(:error)
    end

    context 'khi job thực thi thành công' do
      it 'log Starting trước khi thực thi' do
        test_job_class.perform_now
        expect(Rails.logger).to have_received(:info)
          .with(/\[Job\] Starting TestJob \| ID:/)
      end

      it 'log Completed sau khi thực thi' do
        test_job_class.perform_now
        expect(Rails.logger).to have_received(:info)
          .with(/\[Job\] Completed TestJob \| ID:/)
      end

      it 'thực thi block giữa hai log' do
        execution_order = []

        allow(Rails.logger).to receive(:info) do |msg|
          execution_order << (msg.include?('Starting') ? :start_log : :end_log)
        end

        allow_any_instance_of(test_job_class).to receive(:perform) do
          execution_order << :perform
        end

        test_job_class.perform_now

        expect(execution_order).to eq(%i[start_log perform end_log])
      end
    end

    context 'khi job raise StandardError' do
      let(:failing_job_class) do
        Class.new(described_class) do
          def self.name
            'FailingJob'
          end

          # disable retry để test không bị loop
          discard_on StandardError

          def perform
            raise StandardError, 'something broke'
          end
        end
      end

      it 'log error message' do
        failing_job_class.perform_now
        expect(Rails.logger).to have_received(:error)
          .with(/\[Job\] Failed FailingJob: something broke/)
      end

      it 'log Starting trước khi raise' do
        failing_job_class.perform_now
        expect(Rails.logger).to have_received(:info)
          .with(/\[Job\] Starting FailingJob \| ID:/)
      end

      it 'không log Completed khi có lỗi' do
        failing_job_class.perform_now
        expect(Rails.logger).not_to have_received(:info)
          .with(/\[Job\] Completed FailingJob/)
      end
    end
  end
end