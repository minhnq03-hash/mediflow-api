# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Auth::RefreshTokenService do
  subject(:result) { described_class.call(token: token) }

  let(:user)       { create(:user, status: :active) }
  let(:secret_key) { ENV.fetch('DEVISE_JWT_SECRET_KEY') }

  # ─── Helper tạo JWT token ────────────────────────────────────────────
  def generate_jwt_token(user, exp: 24.hours.from_now.to_i, sub: nil)
    payload = {
      'sub'   => sub || user.id,
      'email' => user.email,
      'role'  => user.primary_role,
      'iat'   => Time.current.to_i,
      'exp'   => exp
    }
    JWT.encode(payload, secret_key, 'HS256')
  end

  describe '#call' do
    # ─── Token hợp lệ, user active ────────────────────────────────────
    context 'khi token hợp lệ và user active' do
      let(:token) { generate_jwt_token(user) }

      it 'trả về success' do
        expect(result.success?).to be true
      end

      it 'trả về new token trong data' do
        expect(result.data[:token]).to be_present
      end

      it 'trả về user trong data' do
        expect(result.data[:user]).to eq(user)
      end

      it 'new token là JWT hợp lệ chứa đúng sub' do
        decoded = JWT.decode(result.data[:token], secret_key, true, algorithm: 'HS256').first
        expect(decoded['sub']).to eq(user.id)
      end
    end

    # ─── Token không thể decode (malformed) ───────────────────────────
    # NOTE: decode_token đã rescue JWT::DecodeError → trả về nil
    # nên tất cả JWT error đều dẫn đến failure('Invalid token')
    context 'khi token malformed' do
      let(:token) { 'this.is.not.valid' }

      it 'trả về failure' do
        expect(result.failure?).to be true
      end

      it 'trả về error: Invalid token' do
        expect(result.errors).to include('Invalid token')
      end
    end

    # ─── Token expired ─────────────────────────────────────────────────
    # NOTE: decode_token rescue JWT::DecodeError (bao gồm cả ExpiredSignature)
    # → trả về nil → failure('Invalid token')
    # Rescue JWT::ExpiredSignature trong #call KHÔNG BAO GIỜ được hit
    context 'khi token đã expired' do
      let(:token) { generate_jwt_token(user, exp: 1.hour.ago.to_i) }

      it 'trả về failure' do
        expect(result.failure?).to be true
      end

      # Behavior thực tế: decode_token nuốt ExpiredSignature → trả về nil
      it 'trả về error: Invalid token (vì decode_token rescue toàn bộ DecodeError)' do
        expect(result.errors).to include('Invalid token')
      end
    end

    # ─── User không tồn tại ────────────────────────────────────────────
    context 'khi sub trong token không tồn tại trong DB' do
      let(:token) { generate_jwt_token(user, sub: 99_999_999) }

      it 'trả về failure' do
        expect(result.failure?).to be true
      end

      it 'trả về error: User not found' do
        expect(result.errors).to include('User not found')
      end
    end

    # ─── User inactive ─────────────────────────────────────────────────
    context 'khi user không active' do
      let(:user)  { create(:user, status: :inactive) }
      let(:token) { generate_jwt_token(user) }

      it 'trả về failure' do
        expect(result.failure?).to be true
      end

      it 'trả về error: Account is inactive' do
        expect(result.errors).to include('Account is inactive')
      end
    end

    # ─── JWT::DecodeError tầng call ────────────────────────────────────
    # Chỉ hit được nếu decode_token raise mà KHÔNG rescue
    # → Phải stub chính decode_token để raise lên tầng call
    context 'khi JWT::DecodeError được raise lên tầng #call' do
      let(:token) { generate_jwt_token(user) }

      before do
        allow_any_instance_of(described_class)
          .to receive(:decode_token)
          .and_raise(JWT::DecodeError, 'Signature verification failed')
      end

      it 'trả về failure' do
        expect(result.failure?).to be true
      end

      it 'trả về error message có chứa lý do' do
        expect(result.errors.first).to include('Invalid token: Signature verification failed')
      end
    end

    # ─── JWT::ExpiredSignature tầng call ───────────────────────────────
    context 'khi JWT::ExpiredSignature được raise lên tầng #call' do
      let(:token) { generate_jwt_token(user) }

      before do
        allow_any_instance_of(described_class)
          .to receive(:decode_token)
          .and_raise(JWT::ExpiredSignature)
      end

      it 'trả về failure' do
        expect(result.failure?).to be true
      end

      it 'trả về error: Token has expired' do
        expect(result.errors).to include('Token has expired')
      end
    end
  end
end