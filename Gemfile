# frozen_string_literal: true

source 'https://rubygems.org'

ruby '3.2.2'

# ─── CORE ─────────────────────────────────────────
gem 'rails', '~> 8.1.3'
gem 'pg', '~> 1.5'
gem 'puma', '>= 5.0'
gem 'bootsnap', require: false
gem 'tzinfo-data', platforms: %i[windows jruby]

# ─── REDIS & CACHE ────────────────────────────────
gem 'redis', '~> 5.0'

# ─── AUTH ─────────────────────────────────────────
gem 'devise', '~> 4.9'
gem 'devise-jwt', '~> 0.11'

# ─── AUTHORIZATION ────────────────────────────────
gem 'pundit', '~> 2.3'
gem 'rolify', '~> 6.0'

# ─── API ──────────────────────────────────────────
gem 'rack-cors', '~> 2.0'
gem 'blueprinter', '~> 1.0'
gem 'kaminari', '~> 1.2'
gem 'versionist', '~> 2.0'

# ─── BACKGROUND JOBS ──────────────────────────────
gem 'sidekiq', '~> 7.0'
gem 'sidekiq-scheduler', '~> 5.0'

# ─── REAL-TIME ────────────────────────────────────
gem 'noticed', '~> 1.6'

# ─── FILE UPLOAD ──────────────────────────────────
gem 'image_processing', '~> 1.2'
gem 'aws-sdk-s3', require: false

# ─── SEARCH ───────────────────────────────────────
gem 'pg_search', '~> 2.3'

# ─── SERIALIZER ───────────────────────────────────
# blueprinter handles this

# ─── SECURITY ─────────────────────────────────────
gem 'rack-attack', '~> 6.7'
gem 'bcrypt', '~> 3.1.7'

# ─── MONITORING ───────────────────────────────────
gem 'sentry-ruby', '~> 5.0'
gem 'sentry-rails', '~> 5.0'
gem 'lograge', '~> 0.14'

# ─── UTILS ────────────────────────────────────────
gem 'interactor', '~> 3.0'
gem 'dry-validation', '~> 1.10'
gem 'money-rails', '~> 1.15'
gem 'pagy', '~> 43.4'
gem 'groupdate', '~> 6.0'
gem 'devise-security', '~> 0.18'
gem 'rotp',     '~> 6.3'  # OTP generation
gem 'rqrcode',  '~> 2.2'  # QR code (optional)
gem 'omniauth-google-oauth2', '~> 1.1'
gem 'omniauth-rails_csrf_protection', '~> 1.0'
gem 'rswag-api'
gem 'rswag-ui'
gem 'connection_pool', '~> 2.4'
gem 'pry'

group :development, :test do
  gem 'debug', platforms: %i[mri windows]
  gem 'dotenv-rails'

  # Testing
  gem 'rspec-rails', '~> 6.0'
  gem 'factory_bot_rails', '~> 6.4'
  gem 'faker', '~> 3.0'
  gem 'shoulda-matchers', '~> 6.0'
  gem 'database_cleaner-active_record', '~> 2.0'
  gem 'simplecov', require: false
  gem 'letter_opener', '~> 1.10'
  gem 'rswag-specs', group: :test
end

group :development do
  gem 'bullet'                 # N+1 detection
  gem 'annotate'               # Schema comments
  gem 'rubocop-rails-omakase', require: false
end

group :test do
  gem 'webmock', '~> 3.0'
  gem 'vcr', '~> 6.0'
end