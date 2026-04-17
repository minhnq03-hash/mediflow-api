# frozen_string_literal: true

class LeaveRequestSerializer < BaseSerializer
  fields :id, :doctor_profile_id, :start_date, :end_date,
         :reason, :status, :admin_note, :approved_at
end