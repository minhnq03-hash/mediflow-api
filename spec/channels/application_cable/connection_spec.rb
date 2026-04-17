# frozen_string_literal: true

require 'rails_helper'

RSpec.describe ApplicationCable::Connection, type: :channel do
  let(:user) { create(:user) }

  let(:valid_token) do
    JWT.encode(
      {
        'sub' => user.id,
        'email' => user.email,
        'exp' => 24.hours.from_now.to_i
      },
      ENV.fetch('DEVISE_JWT_SECRET_KEY'),
      'HS256'
    )
  end

  let(:expired_token) do
    JWT.encode(
      {
        'sub' => user.id,
        'exp' => 1.hour.ago.to_i
      },
      ENV.fetch('DEVISE_JWT_SECRET_KEY'),
      'HS256'
    )
  end

  # ─── Valid Connection ───────────────────────────
  describe 'với token hợp lệ qua params' do
    it 'kết nối thành công' do
      connect '/cable', params: { token: valid_token }
      expect(connection.current_user).to eq(user)
    end
  end

  describe 'với token hợp lệ qua header' do
    it 'kết nối thành công' do
      connect '/cable',
              headers: { 'Authorization' => "Bearer #{valid_token}" }
      expect(connection.current_user).to eq(user)
    end
  end

  # ─── Invalid Connection ─────────────────────────
  describe 'không có token' do
    it 'từ chối kết nối' do
      expect { connect '/cable' }.to have_rejected_connection
    end
  end

  describe 'với token hết hạn' do
    it 'từ chối kết nối' do
      expect {
        connect '/cable', params: { token: expired_token }
      }.to have_rejected_connection
    end
  end

  describe 'với token không hợp lệ' do
    it 'từ chối kết nối' do
      expect {
        connect '/cable', params: { token: 'invalid_token' }
      }.to have_rejected_connection
    end
  end

  describe 'khi user không tồn tại' do
    it 'từ chối kết nối' do
      token = JWT.encode(
        { 'sub' => 99999, 'exp' => 24.hours.from_now.to_i },
        ENV.fetch('DEVISE_JWT_SECRET_KEY'),
        'HS256'
      )
      expect {
        connect '/cable', params: { token: token }
      }.to have_rejected_connection
    end
  end
end