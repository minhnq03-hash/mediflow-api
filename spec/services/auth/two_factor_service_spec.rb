# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Auth::TwoFactorService do
  let(:user) do
    create(:user,
      otp_code:                 nil,
      otp_sent_at:              nil,
      otp_enabled:              false,
      otp_pending_verification: false
    )
  end

  describe '#call' do
    # ════════════════════════════════════════════════════════════════
    # action: :generate
    # ════════════════════════════════════════════════════════════════
    describe 'action: :generate' do
      subject(:result) { described_class.call(action: :generate, user: user) }

      context 'khi gửi OTP thành công' do
        before do
          allow(UserMailer).to receive_message_chain(:send_otp_email, :deliver_later)
          allow(Rails.logger).to receive(:info)
        end

        it 'trả về success' do
          expect(result.success?).to be true
        end

        it 'trả về message xác nhận' do
          expect(result.data[:message]).to eq('OTP sent to your email')
        end

        it 'update otp_code trên user' do
          result
          expect(user.reload.otp_code).to be_present
        end

        it 'otp_code là 6 chữ số' do
          result
          expect(user.reload.otp_code).to match(/\A\d{6}\z/)
        end

        it 'set otp_pending_verification thành true' do
          result
          expect(user.reload.otp_pending_verification).to be true
        end

        it 'set otp_sent_at' do
          result
          expect(user.reload.otp_sent_at).to be_present
        end

        it 'gửi email OTP' do
          expect(UserMailer).to receive_message_chain(:send_otp_email, :deliver_later)
          result
        end

        it 'log info message' do
          result
          expect(Rails.logger).to have_received(:info)
            .with(/\[2FA\] OTP sent to: #{user.email}/)
        end
      end

      context 'khi update! raise StandardError' do
        before do
          allow(user).to receive(:update!).and_raise(StandardError, 'DB error')
        end

        it 'trả về failure' do
          expect(result.failure?).to be true
        end

        it 'trả về error message đúng' do
          expect(result.errors.first).to include('Failed to send OTP')
          expect(result.errors.first).to include('DB error')
        end
      end
    end

    # ════════════════════════════════════════════════════════════════
    # action: :verify
    # ════════════════════════════════════════════════════════════════
    describe 'action: :verify' do
      let(:valid_code) { '123456' }

      let(:user_with_otp) do
        create(:user,
          otp_code:                 valid_code,
          otp_sent_at:              Time.current,
          otp_pending_verification: true,
          otp_enabled:              false
        )
      end

      subject(:result) do
        described_class.call(action: :verify, user: user_with_otp, code: valid_code)
      end

      before { allow(Rails.logger).to receive(:info) }

      context 'khi OTP đúng và còn hạn' do
        it 'trả về success' do
          expect(result.success?).to be true
        end

        it 'trả về message xác nhận' do
          expect(result.data[:message]).to eq('2FA verified successfully')
        end

        it 'set otp_enabled thành true' do
          result
          expect(user_with_otp.reload.otp_enabled).to be true
        end

        it 'clear otp_code sau khi verify' do
          result
          expect(user_with_otp.reload.otp_code).to be_nil
        end

        it 'set otp_pending_verification thành false' do
          result
          expect(user_with_otp.reload.otp_pending_verification).to be false
        end

        it 'log info message' do
          result
          expect(Rails.logger).to have_received(:info)
            .with(/\[2FA\] Verified for: #{user_with_otp.email}/)
        end
      end

      context 'khi không có OTP pending' do
        let(:user_with_otp) do
          create(:user, otp_pending_verification: false)
        end

        it 'trả về failure' do
          expect(result.failure?).to be true
        end

        it 'trả về error message đúng' do
          expect(result.errors).to include('No OTP pending verification')
        end
      end

      context 'khi OTP đã hết hạn (> 10 phút)' do
        let(:user_with_otp) do
          create(:user,
            otp_code:                 valid_code,
            otp_sent_at:              11.minutes.ago,
            otp_pending_verification: true
          )
        end

        it 'trả về failure' do
          expect(result.failure?).to be true
        end

        it 'trả về error message đúng' do
          expect(result.errors).to include('OTP has expired. Please request a new one')
        end

        it 'reset otp_pending_verification về false' do
          result
          expect(user_with_otp.reload.otp_pending_verification).to be false
        end

        it 'clear otp_code' do
          result
          expect(user_with_otp.reload.otp_code).to be_nil
        end
      end

      context 'khi OTP sai' do
        subject(:result) do
          described_class.call(action: :verify, user: user_with_otp, code: 'wrong_code')
        end

        it 'trả về failure' do
          expect(result.failure?).to be true
        end

        it 'trả về error message đúng' do
          expect(result.errors).to include('Invalid OTP code')
        end
      end
    end

    # ════════════════════════════════════════════════════════════════
    # action: :disable
    # ════════════════════════════════════════════════════════════════
    describe 'action: :disable' do
      let(:user_with_2fa) do
        create(:user,
          otp_enabled:              true,
          otp_pending_verification: true,
          otp_code:                 '123456'
        )
      end

      subject(:result) do
        described_class.call(action: :disable, user: user_with_2fa)
      end

      it 'trả về success' do
        expect(result.success?).to be true
      end

      it 'trả về message xác nhận' do
        expect(result.data[:message]).to eq('2FA disabled')
      end

      it 'set otp_enabled thành false' do
        result
        expect(user_with_2fa.reload.otp_enabled).to be false
      end

      it 'set otp_pending_verification thành false' do
        result
        expect(user_with_2fa.reload.otp_pending_verification).to be false
      end

      it 'clear otp_code' do
        result
        expect(user_with_2fa.reload.otp_code).to be_nil
      end
    end

    # ════════════════════════════════════════════════════════════════
    # action: unknown
    # ════════════════════════════════════════════════════════════════
    describe 'action: unknown' do
      subject(:result) do
        described_class.call(action: :unknown_action, user: user)
      end

      it 'trả về nil (case không match)' do
        expect(result).to be_nil
      end
    end
  end
end