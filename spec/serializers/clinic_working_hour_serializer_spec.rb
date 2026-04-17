# frozen_string_literal: true

require 'rails_helper'

RSpec.describe ClinicWorkingHourSerializer do
  let(:wh) { create(:clinic_working_hour, day_of_week: 1) }

  subject(:result) { described_class.render_as_hash(wh) }

  it 'includes required fields' do
    expect(result).to include(
      id:           wh.id,
      day_of_week:  wh.day_of_week,
      open_time:    wh.open_time,
      close_time:   wh.close_time,
      slot_duration:wh.slot_duration,
      max_per_slot: wh.max_per_slot,
      is_open:      wh.is_open
    )
  end

  it 'includes day_name' do
    expect(result[:day_name]).to eq('Monday')
  end
end