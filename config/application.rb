require_relative "boot"
require 'rails/all'
require "rails"
# Pick the frameworks you want:
require "active_model/railtie"
require "active_job/railtie"
require "active_record/railtie"
require "active_storage/engine"
require "action_controller/railtie"
require "action_mailer/railtie"
# require "action_mailbox/engine"
# require "action_text/engine"
require "action_view/railtie"
require "action_cable/engine"
# require "rails/test_unit/railtie"

# Require the gems listed in Gemfile, including any gems
# you've limited to :test, :development, or :production.
Bundler.require(*Rails.groups)

module MediflowApi
  class Application < Rails::Application
    config.load_defaults 8.1

    # API only mode
    config.api_only = true
    config.middleware.use ActionDispatch::Cookies
    config.middleware.use ActionDispatch::Session::CookieStore
    # Timezone
    config.time_zone = 'Asia/Ho_Chi_Minh'
    config.active_record.default_timezone = :utc

    # Autoload paths
    config.autoload_paths += [
      Rails.root.join('app/services'),
      Rails.root.join('app/serializers'),
      Rails.root.join('app/policies'),
      Rails.root.join('app/notifications')
    ]

    # Active Job
    config.active_job.queue_adapter = :sidekiq

    # Logging
    config.log_level = :debug

    # ActionCable
    config.action_cable.mount_path = '/cable'
  end
end
