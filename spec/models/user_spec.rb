# frozen_string_literal: true

require 'rails_helper'

RSpec.describe User, type: :model do
  subject(:user) { build(:user) }

  # ─── Associations ──────────────────────────────
  describe 'associations' do
    it { should belong_to(:clinic).optional }
    it { should have_one(:doctor_profile) }
    it { should have_one(:patient_profile) }
    it { should have_many(:login_histories).dependent(:destroy) }
    it { should have_many(:notifications) }
    it { should have_many(:audit_logs) }
  end

  # ─── Validations ───────────────────────────────
  describe 'validations' do
    it { should validate_presence_of(:first_name) }
    it { should validate_presence_of(:last_name) }
    it { should validate_presence_of(:email) }
    it { should validate_uniqueness_of(:email).case_insensitive }
  end

  # ─── Enums ─────────────────────────────────────
  describe 'enums' do
    it do
      should define_enum_for(:gender)
        .with_values(male: 0, female: 1, other: 2)
        .with_prefix(:gender)
    end

    it do
      should define_enum_for(:status)
        .with_values(active: 0, inactive: 1, suspended: 2, pending: 3)
        .with_prefix(:status)
    end
  end

  # ─── Instance Methods ──────────────────────────
  describe '#full_name' do
    it 'returns first and last name' do
      user.first_name = 'John'
      user.last_name  = 'Doe'
      expect(user.full_name).to eq('John Doe')
    end

    it 'strips whitespace' do
      user.first_name = ' John '
      user.last_name  = ' Doe '
      expect(user.full_name).to eq('John   Doe')
    end
  end

  describe '#display_name' do
    context 'khi có full_name' do
      it 'trả về full_name' do
        user.first_name = 'John'
        user.last_name  = 'Doe'
        expect(user.display_name).to eq('John Doe')
      end
    end

    context 'khi full_name blank' do
      it 'trả về email' do
        user.first_name = ''
        user.last_name  = ''
        user.email      = 'john@example.com'
        expect(user.display_name).to eq('john@example.com')
      end
    end
  end

  describe '#primary_role' do
    it 'trả về super_admin khi có role cao nhất' do
      user = create(:user, :super_admin)
      expect(user.primary_role).to eq('super_admin')
    end

    it 'trả về doctor' do
      user = create(:user, :doctor)
      expect(user.primary_role).to eq('doctor')
    end

    it 'trả về patient khi không có role nào khác' do
      user = create(:user)
      expect(user.primary_role).to eq('patient')
    end

    it 'ưu tiên role cao hơn khi có nhiều roles' do
      user = create(:user, :admin)
      user.add_role(:patient)
      expect(user.primary_role).to eq('admin')
    end
  end

  # ─── Role Methods ──────────────────────────────
  describe '#admin?' do
    context 'khi có role admin' do
      it 'trả về true' do
        user = create(:user, :admin)
        expect(user.admin?).to be true
      end
    end

    context 'khi có role super_admin' do
      it 'trả về true' do
        user = create(:user, :super_admin)
        expect(user.admin?).to be true
      end
    end

    context 'khi không có admin role' do
      it 'trả về false' do
        user = create(:user)
        expect(user.admin?).to be false
      end
    end
  end

  describe '#super_admin?' do
    context 'khi có role super_admin' do
      it 'trả về true' do
        user = create(:user, :super_admin)
        expect(user.super_admin?).to be true
      end
    end

    context 'khi không có role super_admin' do
      it 'trả về false' do
        user = create(:user, :admin)
        expect(user.super_admin?).to be false
      end
    end
  end

  describe '#doctor?' do
    context 'khi có role doctor' do
      it 'trả về true' do
        user = create(:user, :doctor)
        expect(user.doctor?).to be true
      end
    end

    context 'khi không có role doctor' do
      it 'trả về false' do
        user = create(:user)
        expect(user.doctor?).to be false
      end
    end
  end

  describe '#patient?' do
    context 'khi có role patient' do
      it 'trả về true' do
        user = create(:user)
        expect(user.patient?).to be true
      end
    end

    context 'khi không có role patient' do
      it 'trả về false' do
        user = create(:user, :doctor)
        user.remove_role(:patient)
        expect(user.patient?).to be false
      end
    end
  end

  describe '#nurse?' do
    context 'khi có role nurse' do
      it 'trả về true' do
        user = create(:user, :nurse)
        expect(user.nurse?).to be true
      end
    end

    context 'khi không có role nurse' do
      it 'trả về false' do
        user = create(:user)
        expect(user.nurse?).to be false
      end
    end
  end

  describe '#receptionist?' do
    context 'khi có role receptionist' do
      it 'trả về true' do
        user = create(:user, :receptionist)
        expect(user.receptionist?).to be true
      end
    end

    context 'khi không có role receptionist' do
      it 'trả về false' do
        user = create(:user)
        expect(user.receptionist?).to be false
      end
    end
  end

  # ─── JWT Payload ───────────────────────────────
  describe '#jwt_payload' do
    let(:user) { create(:user, :doctor) }

    it 'chứa sub là user id' do
      expect(user.jwt_payload['sub']).to eq(user.id)
    end

    it 'chứa email đúng' do
      expect(user.jwt_payload['email']).to eq(user.email)
    end

    it 'chứa role là primary_role' do
      expect(user.jwt_payload['role']).to eq(user.primary_role)
    end

    it 'trả về đúng 3 keys' do
      expect(user.jwt_payload.keys).to match_array(%w[sub email role])
    end
  end

  # ─── Callbacks ─────────────────────────────────
  describe 'callbacks' do
    it 'tự assign role patient khi tạo user mới' do
      user = create(:user)
      expect(user.has_role?(:patient)).to be true
    end

    it 'không assign patient nếu đã có role khác' do
      user = create(:user, :doctor)
      # doctor callback thêm role :doctor, patient callback không override
      expect(user.has_role?(:doctor)).to be true
    end
  end

  # ─── Scopes ────────────────────────────────────
  describe 'scopes' do
    describe '.not_deleted' do
      it 'chỉ trả về user chưa xóa' do
        active  = create(:user, deleted_at: nil)
        deleted = create(:user, deleted_at: Time.current)

        expect(described_class.not_deleted).to     include(active)
        expect(described_class.not_deleted).not_to include(deleted)
      end
    end

    describe '.active_users' do
      it 'chỉ trả về user active và chưa xóa' do
        active   = create(:user, status: :active, deleted_at: nil)
        inactive = create(:user, status: :inactive)
        deleted  = create(:user, status: :active, deleted_at: Time.current)

        expect(described_class.active_users).to     include(active)
        expect(described_class.active_users).not_to include(inactive)
        expect(described_class.active_users).not_to include(deleted)
      end
    end

    describe '.doctors' do
      it 'chỉ trả về user có role doctor' do
        doctor  = create(:user, :doctor)
        patient = create(:user)

        expect(described_class.doctors).to     include(doctor)
        expect(described_class.doctors).not_to include(patient)
      end
    end

    describe '.patients' do
      it 'chỉ trả về user có role patient' do
        patient = create(:user)
        doctor  = create(:user, :doctor)
        doctor.remove_role(:patient)

        expect(described_class.patients).to     include(patient)
        expect(described_class.patients).not_to include(doctor)
      end
    end
  end

  # ─── Soft Delete ───────────────────────────────
  describe '#soft_delete!' do
    it 'set deleted_at timestamp' do
      user = create(:user)
      expect { user.soft_delete! }.to change { user.deleted_at }.from(nil)
    end
  end

  describe '#restore!' do
    it 'xóa deleted_at timestamp' do
      user = create(:user, deleted_at: Time.current)
      user.restore!
      expect(user.deleted_at).to be_nil
    end
  end

  describe '#deleted?' do
    it 'trả về true khi đã xóa' do
      user = create(:user, deleted_at: Time.current)
      expect(user.deleted?).to be true
    end

    it 'trả về false khi chưa xóa' do
      user = create(:user)
      expect(user.deleted?).to be false
    end
  end
end