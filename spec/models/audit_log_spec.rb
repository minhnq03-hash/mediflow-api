# frozen_string_literal: true

require 'rails_helper'

RSpec.describe AuditLog, type: :model do
  let(:user)   { create(:user) }
  let(:clinic) { create(:clinic) }

  # ─── Associations ──────────────────────────────
  describe 'associations' do
    it { is_expected.to belong_to(:user).optional }
    it { is_expected.to belong_to(:clinic).optional }
  end

  # ─── Validations ───────────────────────────────
  describe 'validations' do
    it { is_expected.to validate_presence_of(:action) }
  end

  # ─── Scopes ────────────────────────────────────
  describe 'scopes' do
    describe '.recent' do
      it 'sắp xếp created_at mới nhất lên trước' do
        old_log = create(:audit_log, user: user, clinic: clinic, created_at: 1.day.ago)
        new_log = create(:audit_log, user: user, clinic: clinic)

        expect(described_class.recent.first).to eq(new_log)
        expect(described_class.recent.last).to  eq(old_log)
      end
    end

    describe '.for_resource' do
      it 'filter đúng theo resource_type và resource_id' do
        log1 = create(:audit_log, user: user, clinic: clinic,
                       resource_type: 'Clinic', resource_id: 1)
        log2 = create(:audit_log, user: user, clinic: clinic,
                       resource_type: 'User',   resource_id: 2)

        result = described_class.for_resource('Clinic', 1)
        expect(result).to     include(log1)
        expect(result).not_to include(log2)
      end
    end

    describe '.by_user' do
      it 'filter đúng theo user_id' do
        user2 = create(:user)
        log1  = create(:audit_log, user: user,  clinic: clinic)
        log2  = create(:audit_log, user: user2, clinic: clinic)

        result = described_class.by_user(user.id)
        expect(result).to     include(log1)
        expect(result).not_to include(log2)
      end
    end

    describe '.by_action' do
      it 'filter đúng theo action' do
        create_log = create(:audit_log, user: user, clinic: clinic, action: 'create')
        update_log = create(:audit_log, :update_action, user: user, clinic: clinic)

        result = described_class.by_action('create')
        expect(result).to     include(create_log)
        expect(result).not_to include(update_log)
      end
    end
  end
end