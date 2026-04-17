# frozen_string_literal: true

require 'rails_helper'

RSpec.describe ClinicHolidaySerializer do
  let(:holiday) { create(:clinic_holiday) }

  subject(:result) { described_class.render_as_hash(holiday) }

  it 'includes required fields' do
    expect(result).to include(
      id:           holiday.id,
      clinic_id:    holiday.clinic_id,
      name:         holiday.name,
      date:         holiday.date,
      recurring:    holiday.recurring,
      holiday_type: holiday.holiday_type
    )
  end
end