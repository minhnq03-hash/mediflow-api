# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Users::DeleteUserService do
  let(:admin) { create(:user, :admin) }
  let(:user)  { create(:user) }

  describe '.call' do
    context 'xóa user khác' do
      subject(:result) do
        described_class.call(user: user, current_user: admin)
      end

      it { expect(result.success?).to be true }

      it 'soft delete - set deleted_at' do
        result
        expect(user.reload.deleted_at).to be_present
      end

      it 'không xóa khỏi DB' do
        result
        expect(User.unscoped.find_by(id: user.id)).to be_present
      end

      it 'không tìm thấy trong not_deleted scope' do
        result
        expect(User.not_deleted).not_to include(user)
      end
    end

    context 'xóa chính mình' do
      subject(:result) do
        described_class.call(user: admin, current_user: admin)
      end

      it { expect(result.success?).to be false }
      it { expect(result.errors).to include('Cannot delete your own account') }

      it 'không xóa account' do
        result
        expect(admin.reload.deleted_at).to be_nil
      end
    end
  end
end