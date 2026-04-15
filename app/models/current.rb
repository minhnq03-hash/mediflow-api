# frozen_string_literal: true

class Current < ActiveSupport::CurrentAttributes
  attribute :user
  attribute :clinic
  attribute :request_id
  attribute :user_agent
  attribute :ip_address
end