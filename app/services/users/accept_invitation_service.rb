# frozen_string_literal: true

module Users
  class AcceptInvitationService < ApplicationService
    def initialize(token:, password:, password_confirmation:)
      @token                 = token
      @password              = password
      @password_confirmation = password_confirmation
    end

    def call
      user = User.find_by(invitation_token: @token)
      return failure(errors: 'Invalid or expired invitation') unless valid_invitation?(user)
      return failure(errors: 'Passwords do not match') unless passwords_match?

      user.accept_invitation!(password: @password)
      success(data: user)
    end

    private

    def valid_invitation?(user)
      user && !user.invitation_expired? && user.invitation_pending?
    end

    def passwords_match?
      @password == @password_confirmation
    end
  end
end