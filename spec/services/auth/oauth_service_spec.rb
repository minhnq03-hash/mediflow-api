# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Auth::OauthService do
  subject(:result) { described_class.call(auth_data: auth_data) }

  let(:auth_data) do
    {
      'provider'    => 'google_oauth2',
      'uid'         => 'google-uid-123',
      'info'        => {
        'email'      => 'test@example.com',
        'first_name' => 'John',
        'last_name'  => 'Doe'
      },
      'credentials' => {
        'token'      => 'oauth-token-abc',
        'expires_at' => 1.day.from_now.to_i
      }
    }
  end

  describe '#call' do
    # ─── Case 1: User chưa tồn tại ─────────────────────────────────
    context 'khi user chưa tồn tại (tạo mới)' do
      it 'trả về success' do
        expect(result.success?).to be true
      end

      it 'tạo user mới' do
        expect { result }.to change(User, :count).by(1)
      end

      it 'trả về user trong data' do
        expect(result.data).to be_a(User)
        expect(result.data.email).to eq('test@example.com')
      end

      it 'set provider và uid cho user' do
        expect(result.data.provider).to eq('google_oauth2')
        expect(result.data.uid).to      eq('google-uid-123')
      end

      it 'set oauth_token cho user' do
        expect(result.data.oauth_token).to eq('oauth-token-abc')
      end

      it 'set status active' do
        expect(result.data.status).to eq('active')
      end

      context 'khi auth_data không có first_name và last_name' do
        before do
          auth_data['info'].delete('first_name')
          auth_data['info'].delete('last_name')
        end

        it 'dùng fallback first_name là Google' do
          expect(result.data.first_name).to eq('Google')
        end

        it 'dùng fallback last_name là User' do
          expect(result.data.last_name).to eq('User')
        end
      end
    end

    # ─── Case 2: User đã tồn tại theo provider + uid ───────────────
    context 'khi user đã tồn tại theo provider + uid' do
      let!(:existing_user) do
        create(:user,
          provider: 'google_oauth2',
          uid:      'google-uid-123',
          email:    'test@example.com'
        )
      end

      it 'trả về success' do
        expect(result.success?).to be true
      end

      it 'không tạo user mới' do
        expect { result }.not_to change(User, :count)
      end

      it 'trả về đúng existing user' do
        expect(result.data.id).to eq(existing_user.id)
      end

      it 'update oauth_token mới nhất' do
        expect(result.data.oauth_token).to eq('oauth-token-abc')
      end

      it 'update oauth_expires_at' do
        expect(result.data.oauth_expires_at).to be_present
      end
    end

    # ─── Case 3: User tồn tại theo email (chưa có OAuth) ───────────
    context 'khi user tồn tại theo email nhưng chưa có provider/uid' do
      let!(:existing_user) do
        create(:user,
          email:    'test@example.com',
          provider: nil,
          uid:      nil
        )
      end

      it 'trả về success' do
        expect(result.success?).to be true
      end

      it 'không tạo user mới' do
        expect { result }.not_to change(User, :count)
      end

      it 'gắn provider và uid vào existing user' do
        expect(result.data.provider).to eq('google_oauth2')
        expect(result.data.uid).to      eq('google-uid-123')
      end
    end

    # ─── Case 4: StandardError trong find_or_create_user ───────────
    context 'khi xảy ra StandardError trong find_or_create_user' do
      before do
        allow(User).to receive(:find_by).and_raise(StandardError, 'DB connection lost')
        allow(Rails.logger).to receive(:error)
      end

      it 'trả về failure' do
        expect(result.failure?).to be true
      end

      it 'trả về error message đúng' do
        expect(result.errors).to include('OAuth authentication failed')
      end

      it 'log error message' do
        result
        expect(Rails.logger).to have_received(:error)
          .with(/\[OAuth\] Failed: DB connection lost/)
      end
    end
  end
end