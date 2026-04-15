# frozen_string_literal: true

class CustomFailureApp < Devise::FailureApp
  def respond
    self.status        = 401
    self.content_type  = 'application/json'
    self.response_body = {
      success: false,
      message: 'Authentication required',
      errors:  ['You need to sign in first'],
      code:    'UNAUTHORIZED'
    }.to_json
  end
end