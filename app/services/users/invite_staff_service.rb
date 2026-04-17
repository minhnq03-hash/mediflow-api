# frozen_string_literal: true

module Users
  class InviteStaffService < ApplicationService
    VALID_STAFF_ROLES = %w[doctor nurse receptionist admin].freeze

    def initialize(clinic:, params:, invited_by:)
      @clinic     = clinic
      @params     = params
      @invited_by = invited_by
    end

    def call
      return failure(errors: 'Invalid role') unless valid_role?

      user = build_user
      return failure(errors: user.errors.full_messages) unless user.save

      user.add_role(@params[:role])
      UserMailer.invitation_email(user).deliver_later

      Rails.logger.info "[InviteStaff] #{@params[:role]} invited: #{user.email} by #{@invited_by.email}"
      success(data: user)
    end

    private

    def valid_role?
      VALID_STAFF_ROLES.include?(@params[:role].to_s)
    end

    def build_user
      User.new(
        email:            @params[:email],
        first_name:       @params[:first_name],
        last_name:        @params[:last_name],
        clinic_id:        @clinic.id,
        invited_by_id:    @invited_by.id,
        invitation_token: SecureRandom.urlsafe_base64(32),
        invitation_sent_at: Time.current,
        password:         Devise.friendly_token, # temp password
        status:           :pending
      )
    end
  end
end