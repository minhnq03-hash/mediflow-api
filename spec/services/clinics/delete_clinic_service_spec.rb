# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Clinics::DeleteClinicService do
  let(:admin)  { create(:user, :super_admin) }
  let(:clinic) { create(:clinic) }

  describe '.call' do
    subject(:result) do
      described_class.call(clinic: clinic, current_user: admin)
    end

    it { expect(result.success?).to be true }

    it 'soft delete - set deleted_at' do
      result
      expect(clinic.reload.deleted_at).to be_present
    end

    it 'không xóa khỏi DB' do
      result
      expect(Clinic.unscoped.find_by(id: clinic.id)).to be_present
    end

    it 'không tìm thấy trong scope not_deleted' do
      result
      expect(Clinic.not_deleted).not_to include(clinic)
    end
  end
end