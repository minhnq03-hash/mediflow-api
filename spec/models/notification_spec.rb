# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Notification, type: :model do
  let(:user) { create(:user) }

  # ─── Associations ──────────────────────────────
  describe 'associations' do
    it { is_expected.to belong_to(:recipient).without_validating_presence }
  end

  # ─── Scopes ────────────────────────────────────
  describe 'scopes' do
    describe '.unread' do
      it 'chỉ trả về notification chưa đọc' do
        unread = Notification.create!(
          recipient: user, type: 'Noticed::Notification',
          params: {}, read_at: nil
        )
        read = Notification.create!(
          recipient: user, type: 'Noticed::Notification',
          params: {}, read_at: Time.current
        )
        expect(Notification.unread).to     include(unread)
        expect(Notification.unread).not_to include(read)
      end
    end

    describe '.read' do
      it 'chỉ trả về notification đã đọc' do
        unread = Notification.create!(
          recipient: user, type: 'Noticed::Notification',
          params: {}, read_at: nil
        )
        read = Notification.create!(
          recipient: user, type: 'Noticed::Notification',
          params: {}, read_at: Time.current
        )
        expect(Notification.read).to     include(read)
        expect(Notification.read).not_to include(unread)
      end
    end

    describe '.recent' do
      it 'sắp xếp mới nhất lên trước' do
        old_n = Notification.create!(
          recipient: user, type: 'Noticed::Notification',
          params: {}, created_at: 1.day.ago
        )
        new_n = Notification.create!(
          recipient: user, type: 'Noticed::Notification',
          params: {}
        )
        expect(Notification.recent.first).to eq(new_n)
        expect(Notification.recent.last).to  eq(old_n)
      end
    end
  end

  # ─── Instance Methods ──────────────────────────
  describe '#mark_as_read!' do
    it 'set read_at khi chưa đọc' do
      notification = Notification.create!(
        recipient: user, type: 'Noticed::Notification',
        params: {}, read_at: nil
      )
      notification.mark_as_read!
      expect(notification.reload.read_at).to be_present
    end

    it 'không update nếu đã đọc rồi' do
      read_at = 1.hour.ago
      notification = Notification.create!(
        recipient: user, type: 'Noticed::Notification',
        params: {}, read_at: read_at
      )
      notification.mark_as_read!
      expect(notification.reload.read_at.to_i).to eq(read_at.to_i)
    end
  end
end