# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Appointments::ListAppointmentsService do
  let(:patient) { create(:user, :patient) }
  let(:scope) { Appointment.where(patient_id: patient.id).ordered }

  let!(:upcoming_pending) do
    create(
      :appointment,
      patient: patient,
      status: :pending,
      scheduled_date: Date.current + 1.day,
      scheduled_time: '08:00:00',
      notes: 'đau đầu'
    )
  end

  let!(:upcoming_confirmed) do
    create(
      :appointment,
      patient: patient,
      status: :confirmed,
      scheduled_date: Date.current + 2.days,
      scheduled_time: '09:00:00',
      notes: 'khám lại'
    )
  end

  let!(:past_completed) do
    create(
      :appointment,
      patient: patient,
      status: :completed,
      scheduled_date: Date.current + 10.days,
      scheduled_time: '10:00:00',
      notes: 'doctor follow-up'
    ).tap do |appt|
      appt.update_columns(
        scheduled_date: Date.current - 7.days,
        scheduled_time: '10:00:00'
      )
    end
  end

  let!(:past_cancelled) do
    create(
      :appointment,
      patient: patient,
      status: :cancelled,
      scheduled_date: Date.current + 11.days,
      scheduled_time: '11:00:00',
      notes: 'cardiology consult'
    ).tap do |appt|
      appt.update_columns(
        scheduled_date: Date.current - 10.days,
        scheduled_time: '11:00:00'
      )
    end
  end

  describe '.call' do
    context 'when filtering by tab upcoming' do
      let(:params) { ActionController::Parameters.new(tab: 'upcoming') }

      it 'returns only pending and confirmed appointments' do
        result = described_class.call(scope: scope, params: params)

        expect(result[:appointments]).to contain_exactly(upcoming_pending, upcoming_confirmed)
      end
    end

    context 'when filtering by tab past' do
      let(:params) { ActionController::Parameters.new(tab: 'past') }

      it 'returns only past-status appointments' do
        result = described_class.call(scope: scope, params: params)

        expect(result[:appointments]).to contain_exactly(past_completed, past_cancelled)
      end
    end

    context 'when filtering by status' do
      let(:params) { ActionController::Parameters.new(status: 'completed') }

      it 'returns only matching status' do
        result = described_class.call(scope: scope, params: params)

        expect(result[:appointments]).to contain_exactly(past_completed)
      end
    end

    context 'when filtering by query' do
      let(:params) { ActionController::Parameters.new(q: 'doctor') }

      it 'matches appointments by notes' do
        result = described_class.call(scope: scope, params: params)

        expect(result[:appointments]).to contain_exactly(past_completed)
      end
    end

    context 'when filtering by date range' do
      let(:params) do
        ActionController::Parameters.new(
          from_date: (Date.current - 8.days).to_s,
          to_date: (Date.current - 1.day).to_s
        )
      end

      it 'returns appointments within date range' do
        result = described_class.call(scope: scope, params: params)

        expect(result[:appointments]).to contain_exactly(past_completed)
      end
    end

    context 'when paginating results' do
      before do
        12.times do |i|
          create(
            :appointment,
            patient: patient,
            status: :pending,
            scheduled_date: Date.current + (20 + i).days,
            scheduled_time: format('%02d:00:00', (i % 10) + 8)
          )
        end
      end

      let(:params) do
        ActionController::Parameters.new(
          tab: 'upcoming',
          page: 1,
          per_page: 5
        )
      end

      it 'limits records by per_page' do
        result = described_class.call(scope: scope, params: params)

        expect(result[:appointments].size).to eq(5)
      end

      it 'returns pagination meta' do
        result = described_class.call(scope: scope, params: params)

        expect(result[:meta]).to include(
          :page,
          :per_page,
          :total_count,
          :total_pages,
          :has_next_page
        )
        expect(result[:meta][:page]).to eq(1)
        expect(result[:meta][:per_page]).to eq(5)
      end
    end

    context 'when page and per_page are invalid' do
      let(:params) do
        ActionController::Parameters.new(
          page: 0,
          per_page: -1
        )
      end

      it 'falls back to default pagination values' do
        result = described_class.call(scope: scope, params: params)

        expect(result[:meta][:page]).to eq(1)
        expect(result[:meta][:per_page]).to eq(described_class::DEFAULT_PER_PAGE)
      end
    end
  end
end