# frozen_string_literal: true

require 'rails_helper'

RSpec.describe LeaveRequest, type: :model do
  let(:doctor_profile) { create(:doctor_profile) }

  describe 'associations' do
    it { is_expected.to belong_to(:doctor_profile) }
    it { is_expected.to belong_to(:approved_by).class_name('User').optional }
  end

  describe 'validations' do
    it { is_expected.to validate_presence_of(:start_date) }
    it { is_expected.to validate_presence_of(:end_date) }
    it { is_expected.to validate_presence_of(:reason) }

    context 'end_after_start' do
      it 'invalid khi end_date < start_date' do
        lr = build(:leave_request, start_date: Date.current + 2.days, end_date: Date.current)
        expect(lr).not_to be_valid
        expect(lr.errors[:end_date]).to be_present
      end
    end

    context 'no_overlap_with_existing' do
      before do
        create(:leave_request,
          doctor_profile:,
          start_date: Date.current + 5.days,
          end_date:   Date.current + 10.days,
          status:     :pending
        )
      end

      it 'invalid khi overlap với leave request khác' do
        overlap = build(:leave_request,
          doctor_profile:,
          start_date: Date.current + 7.days,
          end_date:   Date.current + 12.days
        )
        expect(overlap).not_to be_valid
        expect(overlap.errors[:base]).to be_present
      end

      it 'valid nếu không overlap' do
        no_overlap = build(:leave_request,
          doctor_profile:,
          start_date: Date.current + 15.days,
          end_date:   Date.current + 16.days
        )
        expect(no_overlap).to be_valid
      end
    end
  end

  describe '#covers_date?' do
    let(:leave) { build(:leave_request, start_date: Date.current + 5.days, end_date: Date.current + 10.days) }

    it 'true khi date nằm trong range' do
      expect(leave.covers_date?(Date.current + 7.days)).to be true
    end

    it 'false khi date ngoài range' do
      expect(leave.covers_date?(Date.current + 11.days)).to be false
    end
  end
end