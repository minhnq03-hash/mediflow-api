# frozen_string_literal: true

require 'rails_helper'

RSpec.describe LeaveRequestSerializer do
  let(:leave) { create(:leave_request) }

  subject(:result) { described_class.render_as_hash(leave) }

  it 'includes required fields' do
    expect(result).to include(
      id:               leave.id,
      doctor_profile_id:leave.doctor_profile_id,
      start_date:       leave.start_date,
      end_date:         leave.end_date,
      reason:           leave.reason,
      status:           leave.status
    )
  end
end