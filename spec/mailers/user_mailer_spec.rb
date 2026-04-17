# frozen_string_literal: true

require 'rails_helper'

RSpec.describe UserMailer, type: :mailer do
  let(:user) { create(:user, email: 'test@example.com') }

  describe '#send_otp_email' do
    let(:otp)  { '123456' }
    let(:mail) { described_class.send_otp_email(user, otp) }

    it 'gửi đến đúng email' do
      expect(mail.to).to eq([user.email])
    end

    it 'from đúng address' do
      expect(mail.from).to include('minhnq03@ominext.com')
    end

    it 'subject chứa verification' do
      expect(mail.subject).to include('verification')
    end

    it 'body chứa OTP code' do
      expect(mail.body.encoded).to include(otp)
    end

    it 'body chứa tên user' do
      decoded_body = CGI.unescapeHTML(mail.body.encoded)
      expect(decoded_body).to include(user.full_name)
    end

    it 'body chứa thời gian hết hạn' do
      expect(mail.body.encoded).to include('10 minutes')
    end
  end

  describe '#invitation_email' do
    let(:invited_user) do
      create(:user,
        invitation_token:    'test-token-123',
        invitation_sent_at:  Time.current,
        first_name:          'John',
        last_name:           'Doe'
      )
    end
  
    let(:mail) { described_class.invitation_email(invited_user) }
  
    before do
      allow(ENV).to receive(:fetch).with('FRONTEND_URL').and_return('https://app.mediflow.com')
    end
  
    it 'gửi đến đúng email' do
      expect(mail.to).to include(invited_user.email)
    end
  
    it 'có subject đúng' do
      expect(mail.subject).to eq('[MediFlow] You have been invited')
    end
  
    it 'body chứa invitation link' do
      expect(CGI.unescapeHTML(mail.body.encoded))
        .to include('https://app.mediflow.com/auth/accept-invitation?token=test-token-123')
    end
  
    it 'body chứa thời hạn 48 hours' do
      expect(CGI.unescapeHTML(mail.body.encoded)).to include('48 hours')
    end
  end
end