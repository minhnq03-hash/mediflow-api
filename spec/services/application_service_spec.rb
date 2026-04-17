# frozen_string_literal: true

require 'rails_helper'

RSpec.describe ApplicationService do
  # Anonymous subclass - initialize nhận keyword arg riêng
  let(:service_class) do
    Class.new(described_class) do
      def initialize(should_fail: false)
        @should_fail = should_fail
      end

      def call
        if @should_fail
          failure(errors: 'Something went wrong')
        else
          success(data: { id: 1 })
        end
      end
    end
  end

  # ─── Result#failure? ────────────────────────────────────────────────
  describe 'Result' do
    describe '#failure?' do
      context 'khi success?: false' do
        subject(:result) { described_class::Result.new(success?: false, data: nil, errors: []) }

        it 'trả về true' do
          expect(result.failure?).to be true
        end
      end

      context 'khi success?: true' do
        subject(:result) { described_class::Result.new(success?: true, data: nil, errors: []) }

        it 'trả về false' do
          expect(result.failure?).to be false
        end
      end
    end

    describe '#success?' do
      context 'khi success?: true' do
        subject(:result) { described_class::Result.new(success?: true, data: nil, errors: []) }

        it 'trả về true' do
          expect(result.success?).to be true
        end
      end

      context 'khi success?: false' do
        subject(:result) { described_class::Result.new(success?: false, data: nil, errors: []) }

        it 'trả về false' do
          expect(result.success?).to be false
        end
      end
    end
  end

  # ─── .call ──────────────────────────────────────────────────────────
  describe '.call' do
    it 'khởi tạo instance và gọi #call, trả về Result' do
      result = service_class.call
      expect(result).to be_a(described_class::Result)
    end
  end

  # ─── #success ───────────────────────────────────────────────────────
  describe '#success' do
    subject(:result) { service_class.call }

    it { expect(result.success?).to be true }
    it { expect(result.failure?).to be false }
    it { expect(result.data).to eq({ id: 1 }) }
    it { expect(result.errors).to eq([]) }
  end

  # ─── #failure ───────────────────────────────────────────────────────
  describe '#failure' do
    subject(:result) { service_class.call(should_fail: true) }

    it { expect(result.success?).to be false }
    it { expect(result.failure?).to be true }
    it { expect(result.data).to be_nil }
    it { expect(result.errors).to eq(['Something went wrong']) }

    it 'log warn message với tên class và errors' do
      allow(Rails.logger).to receive(:warn)
      result
      expect(Rails.logger).to have_received(:warn)
        .with(match(/Failed: Something went wrong/))
    end
  end
end