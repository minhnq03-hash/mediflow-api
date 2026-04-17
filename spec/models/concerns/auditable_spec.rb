# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Auditable, type: :model do
  # ── THIẾT KẾ ĐÚNG ────────────────────────────────────────────────────
  # Vấn đề: Không biết model nào include Auditable
  # → Tạo anonymous AR subclass dùng table 'users' thực tế
  # → Class này include Auditable → có đầy đủ AR callbacks
  # → Instance của nó có log_audit, log_create, log_update, log_destroy
  #
  # Lý do dùng table 'users':
  # → Table tồn tại trong test DB → AR không raise lỗi
  # → Không cần migration mới
  # ─────────────────────────────────────────────────────────────────────

  let(:auditable_class) do
    Class.new(ApplicationRecord) do
      self.table_name = 'users'
      include Auditable

      # Cần define để RSpec message có ý nghĩa
      def self.name = 'TestModel'
    end
  end

  let(:current_user) { create(:user) }

  before do
    Current.user = current_user
    allow(Rails.logger).to receive(:error)
  end

  after { Current.reset }

  # ─── Module structure ────────────────────────────────────────────────
  describe 'module structure' do
    it 'là ActiveSupport::Concern' do
      expect(described_class.ancestors).to include(ActiveSupport::Concern)
    end

    it 'định nghĩa đủ private instance methods' do
      expect(described_class.private_instance_methods).to include(
        :log_create,
        :log_update,
        :log_destroy,
        :log_audit
      )
    end
  end

  # ─── Callbacks registration ──────────────────────────────────────────
  describe 'callbacks registration' do
    # Dùng auditable_class (AR + include Auditable) → callbacks tồn tại
    it 'đăng ký after_create :log_create' do
      filters = auditable_class._create_callbacks
                               .select { |cb| cb.kind == :after }
                               .map(&:filter)
      expect(filters).to include(:log_create)
    end

    it 'đăng ký after_update :log_update' do
      filters = auditable_class._update_callbacks
                               .select { |cb| cb.kind == :after }
                               .map(&:filter)
      expect(filters).to include(:log_update)
    end

    it 'đăng ký after_destroy :log_destroy' do
      filters = auditable_class._destroy_callbacks
                               .select { |cb| cb.kind == :after }
                               .map(&:filter)
      expect(filters).to include(:log_destroy)
    end
  end

  # ─── #log_audit ──────────────────────────────────────────────────────
  describe '#log_audit' do
    # Instance của auditable_class → có log_audit method → stub/expect được
    let(:target) { auditable_class.new(id: 999) }

    context 'khi có current_user' do
      it 'tạo AuditLog với đúng params' do
        expect(AuditLog).to receive(:create!).with(
          hash_including(
            user_id:       current_user.id,
            action:        'create',
            resource_type: 'TestModel',
            resource_id:   999,
            changes_data:  {}
          )
        )
        target.send(:log_audit, 'create', {})
      end

      it 'dùng clinic_id từ chính record nếu có' do
        allow(target).to receive(:try).with(:clinic_id).and_return(99)
        expect(AuditLog).to receive(:create!).with(hash_including(clinic_id: 99))
        target.send(:log_audit, 'create', {})
      end

      it 'fallback clinic_id từ current_user khi record không có' do
        allow(target).to receive(:try).with(:clinic_id).and_return(nil)
        allow(current_user).to receive(:try).with(:clinic_id).and_return(55)
        expect(AuditLog).to receive(:create!).with(hash_including(clinic_id: 55))
        target.send(:log_audit, 'create', {})
      end
    end

    context 'khi không có current_user' do
      before { Current.user = nil }

      it 'không tạo AuditLog' do
        expect(AuditLog).not_to receive(:create!)
        target.send(:log_audit, 'create', {})
      end
    end

    context 'khi AuditLog.create! raise StandardError' do
      before do
        allow(AuditLog).to receive(:create!).and_raise(StandardError, 'DB error')
      end

      it 'không raise error ra ngoài' do
        expect { target.send(:log_audit, 'create', {}) }.not_to raise_error
      end

      it 'log error message đúng format' do
        target.send(:log_audit, 'create', {})
        expect(Rails.logger).to have_received(:error).with(
          match(/\[AuditLog\] Failed to log create for TestModel#999/)
        )
      end
    end
  end

  # ─── #log_create ─────────────────────────────────────────────────────
  describe '#log_create' do
    let(:target) { auditable_class.new(id: 1) }

    it 'gọi log_audit với action create và empty changes' do
      expect(target).to receive(:log_audit).with('create', {})
      target.send(:log_create)
    end
  end

  # ─── #log_update ─────────────────────────────────────────────────────
  describe '#log_update' do
    let(:target) { auditable_class.new(id: 1) }

    context 'khi saved_changes blank' do
      before { allow(target).to receive(:saved_changes).and_return({}) }

      it 'không gọi log_audit' do
        expect(target).not_to receive(:log_audit)
        target.send(:log_update)
      end
    end

    context 'khi saved_changes có dữ liệu' do
      before do
        allow(target).to receive(:saved_changes).and_return(
          'first_name' => %w[OldName NewName],
          'updated_at' => [1.hour.ago, Time.current]
        )
      end

      it 'gọi log_audit với action update' do
        expect(target).to receive(:log_audit).with('update', anything)
        target.send(:log_update)
      end

      it 'loại bỏ updated_at khỏi changes truyền vào log_audit' do
        captured_changes = nil
        allow(target).to receive(:log_audit) { |_action, ch| captured_changes = ch }

        target.send(:log_update)

        expect(captured_changes).to     have_key('first_name')
        expect(captured_changes).not_to have_key('updated_at')
      end
    end
  end

  # ─── #log_destroy ────────────────────────────────────────────────────
  describe '#log_destroy' do
    let(:target) { auditable_class.new(id: 1) }

    it 'gọi log_audit với action destroy và empty changes' do
      expect(target).to receive(:log_audit).with('destroy', {})
      target.send(:log_destroy)
    end
  end
end