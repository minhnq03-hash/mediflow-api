# frozen_string_literal: true
class User < ApplicationRecord
  before_validation :set_default_status, on: :create
  VALID_ROLES = %w[super_admin admin doctor nurse receptionist patient].freeze
  rolify
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable,
         :registerable,
         :recoverable,
         :validatable,
         :omniauthable,
         :lockable, 
         :jwt_authenticatable,
         jwt_revocation_strategy: JwtDenylist,
         omniauth_providers: [:google_oauth2]
  # ─── Associations ──────────────────────────────
  belongs_to :clinic, optional: true
  has_one :doctor_profile, dependent: :destroy
  has_one :patient_profile, dependent: :destroy
  has_many :audit_logs, dependent: :nullify
  has_many :notifications, as: :recipient, dependent: :destroy
  has_many :login_histories, dependent: :destroy

  # ─── ActiveStorage ─────────────────────────────
  # has_one_attached :avatar_image  # Phase 3

  # ─── Validations ───────────────────────────────
  validates :first_name, presence: true, length: { minimum: 1, maximum: 50 }
  validates :last_name, presence: true, length: { minimum: 1, maximum: 50 }
  validates :phone, format: { with: /\A(\+84|0)[0-9]{9,10}\z/ }, allow_blank: true
  validates :status, presence: true

  # ─── Enums ─────────────────────────────────────
  enum :gender, {
    male: 0,
    female: 1,
    other: 2
  }, prefix: true

  enum :status, {
    pending: 3,
    active: 0,
    inactive: 1,
    suspended: 2
  }, prefix: true

  # ─── Scopes ────────────────────────────────────
  scope :not_deleted, -> { where(deleted_at: nil) }
  scope :active_users, -> { status_active.not_deleted }
  scope :doctors, -> { joins(:roles).where(roles: { name: 'doctor' }) }
  scope :patients, -> { joins(:roles).where(roles: { name: 'patient' }) }

  # ─── Callbacks ─────────────────────────────────
  after_create :assign_default_role

  # ─── Instance Methods ──────────────────────────
  def full_name
    "#{first_name} #{last_name}".strip
  end

  def display_name
    full_name.presence || email
  end

  def admin?
    has_role?(:admin) || has_role?(:super_admin)
  end

  def doctor?
    has_role?(:doctor)
  end

  def patient?
    has_role?(:patient)
  end

  def nurse?
    has_role?(:nurse)
  end

  def receptionist?
    has_role?(:receptionist)
  end

  def super_admin?
    has_role?(:super_admin)
  end

  def primary_role
    %w[super_admin admin doctor nurse receptionist patient].find do |role|
      has_role?(role)
    end
  end

  # ─── JWT payload ───────────────────────────────
  def jwt_payload
    {
      'sub' => id,
      'email' => email,
      'role' => primary_role
    }
  end

  def invitation_pending?
    invitation_token.present? && invitation_accepted_at.nil?
  end
  
  def invitation_expired?
    invitation_sent_at && invitation_sent_at < 48.hours.ago
  end
  
  def accept_invitation!(password:)
    update!(
      password:,
      invitation_token:       nil,
      invitation_accepted_at: Time.current,
      status:                 :active
    )
  end

  private

  def set_default_status
    self.status ||= :active
  end

  def assign_default_role
    add_role(:patient) if roles.blank?
  end
end
