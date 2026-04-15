# frozen_string_literal: true

Rails.application.configure do
  config.lograge.enabled = true
  config.lograge.base_controller_class = 'ActionController::API'

  config.lograge.custom_payload do |controller|
    {
      request_id: Current.request_id,
      # ✅ Dùng try thay vì gọi trực tiếp
      user_id: controller.try(:current_user)&.id,
      host:    controller.request.host
    }
  rescue StandardError
    { request_id: Current.request_id }
  end

  config.lograge.custom_options = lambda do |event|
    {
      time:      Time.at(event.time.to_f).iso8601,
      exception: event.payload[:exception]&.first,
    }.compact
  end
end