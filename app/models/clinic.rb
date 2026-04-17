# frozen_string_literal: true

class Clinic < ApplicationRecord
  # ─── Associations ──────────────────────────────
  has_many :users, dependent: :nullify
  has_many :departments, dependent: :destroy
  has_many :doctor_profiles, dependent: :destroy
  has_many :audit_logs, dependent: :destroy
  has_many :rooms, dependent: :destroy
  has_many :clinic_working_hours, dependent: :destroy
  has_many :clinic_holidays, dependent: :destroy
  has_many :service_catalogs, dependent: :destroy 

  # ─── Validations ───────────────────────────────
  validates :name, presence: true, length: { minimum: 2, maximum: 100 }
  validates :slug, presence: true, uniqueness: true,
                   format: { with: /\A[a-z0-9-]+\z/, message: 'only lowercase letters, numbers and hyphens' }
  validates :email, format: { with: URI::MailTo::EMAIL_REGEXP }, allow_blank: true
  validates :status, presence: true

  # ─── Enums ─────────────────────────────────────
  enum :status, {
    active: 0,
    inactive: 1,
    suspended: 2
  }, prefix: true

  # ─── Scopes ────────────────────────────────────
  scope :not_deleted, -> { where(deleted_at: nil) }
  scope :ordered, -> { order(created_at: :desc) }

  # ─── Callbacks ─────────────────────────────────
  before_validation :generate_slug, on: :create

  # ─── Search ────────────────────────────────────
  include PgSearch::Model
  pg_search_scope :search_by_name,
                  against: %i[name address city],
                  using: {
                    tsearch: { prefix: true }
                  }

  # ─── Instance Methods ──────────────────────────
  def full_address
    [address, city].compact.join(', ')
  end

  def doctors_count
    doctor_profiles.where(status: :active).count
  end

  private

  def generate_slug
    return if slug.present?

    self.slug = name.to_s.downcase
                    .gsub(/[àáạảãâầấậẩẫăằắặẳẵ]/, 'a')
                    .gsub(/[èéẹẻẽêềếệểễ]/, 'e')
                    .gsub(/[ìíịỉĩ]/, 'i')
                    .gsub(/[òóọỏõôồốộổỗơờớợởỡ]/, 'o')
                    .gsub(/[ùúụủũưừứựửữ]/, 'u')
                    .gsub(/[ỳýỵỷỹ]/, 'y')
                    .gsub(/[đ]/, 'd')
                    .gsub(/[^a-z0-9\s-]/, '')
                    .gsub(/\s+/, '-')
                    .gsub(/-+/, '-')
                    .strip

    # Ensure uniqueness
    base_slug = slug
    counter = 1
    while Clinic.exists?(slug: self.slug)
      self.slug = "#{base_slug}-#{counter}"
      counter += 1
    end
  end
end