# frozen_string_literal: true

require 'rails_helper'

RSpec.describe ClinicHoliday, type: :model do
  let(:clinic) { create(:clinic) }

  describe 'associations' do
    it { is_expected.to belong_to(:clinic) }
  end

  describe 'validations' do
    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_presence_of(:date) }

    context 'no duplicate holiday' do
      before { create(:clinic_holiday, clinic:, date: Date.new(2025, 1, 1)) }

      it 'rejects duplicate date in same clinic' do
        dup = build(:clinic_holiday, clinic:, date: Date.new(2025, 1, 1))
        expect(dup).not_to be_valid
        expect(dup.errors[:date]).to be_present
      end

      it 'allows same date in different clinic' do
        other = build(:clinic_holiday, clinic: create(:clinic), date: Date.new(2025, 1, 1))
        expect(other).to be_valid
      end
    end
  end

  # ─── Scopes ──────────────────────────────────────────────────────
  describe 'scopes' do
    describe '.upcoming' do
      it 'trả về holiday có date >= hôm nay' do
        future  = create(:clinic_holiday, clinic:, date: Date.current + 10.days, recurring: false)
        past    = create(:clinic_holiday, clinic:, date: Date.current - 10.days, recurring: false)

        expect(described_class.upcoming).to     include(future)
        expect(described_class.upcoming).not_to include(past)
      end

      it 'luôn trả về recurring holiday dù date đã qua' do
        old_recurring = create(:clinic_holiday, :recurring,
          clinic:, date: Date.current - 365.days
        )
        expect(described_class.upcoming).to include(old_recurring)
      end

      it 'không trả về soft deleted holiday' do
        deleted = create(:clinic_holiday, clinic:,
          date:       Date.current + 5.days,
          deleted_at: Time.current
        )
        expect(described_class.upcoming).not_to include(deleted)
      end

      it 'sắp xếp theo date tăng dần' do
        later   = create(:clinic_holiday, clinic:, date: Date.current + 20.days, recurring: false)
        sooner  = create(:clinic_holiday, clinic:, date: Date.current + 5.days,  recurring: false)

        expect(described_class.upcoming.first).to eq(sooner)
        expect(described_class.upcoming.last).to  eq(later)
      end
    end
  end

  # ─── Class Methods ───────────────────────────────────────────────
  describe '.holiday_on?' do
    context 'khi có one_time holiday' do
      before { create(:clinic_holiday, clinic:, date: Date.new(2025, 1, 1), recurring: false) }

      it 'trả về true đúng ngày' do
        expect(described_class.holiday_on?(Date.new(2025, 1, 1), clinic.id)).to be true
      end

      it 'trả về false ngày khác' do
        expect(described_class.holiday_on?(Date.new(2025, 1, 2), clinic.id)).to be false
      end
    end

    context 'khi có recurring holiday' do
      before { create(:clinic_holiday, :recurring, clinic:, date: Date.new(2020, 1, 1)) }

      it 'trả về true cho năm khác cùng ngày/tháng' do
        expect(described_class.holiday_on?(Date.new(2025, 1, 1), clinic.id)).to be true
      end

      it 'trả về false cho ngày khác' do
        expect(described_class.holiday_on?(Date.new(2025, 1, 2), clinic.id)).to be false
      end
    end

    context 'khi soft deleted' do
      before do
        create(:clinic_holiday, clinic:, date: Date.new(2025, 1, 1), deleted_at: Time.current)
      end

      it 'trả về false' do
        expect(described_class.holiday_on?(Date.new(2025, 1, 1), clinic.id)).to be false
      end
    end
  end

  # ─── Instance Methods ────────────────────────────────────────────
  describe '#soft_delete!' do
    it 'sets deleted_at' do
      holiday = create(:clinic_holiday, clinic:)
      expect { holiday.soft_delete! }.to change { holiday.reload.deleted_at }.from(nil)
    end
  end
end