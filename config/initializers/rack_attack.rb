# frozen_string_literal: true

class Rack::Attack
  # Cache store
  Rack::Attack.cache.store = ActiveSupport::Cache::RedisCacheStore.new(
    url: ENV.fetch('REDIS_URL', 'redis://localhost:6379/0')
  )

  # ─── Throttles ──────────────────────────────────
  # Giới hạn 5 login attempts per IP trong 20 giây
  throttle('logins/ip', limit: 5, period: 20) do |req|
    req.ip if req.path == '/api/v1/auth/sign_in' && req.post?
  end

  # Giới hạn 3 đăng ký per IP trong 1 phút
  throttle('registrations/ip', limit: 3, period: 60) do |req|
    req.ip if req.path == '/api/v1/auth/sign_up' && req.post?
  end

  # Giới hạn 100 requests per IP trong 1 phút
  throttle('req/ip', limit: 100, period: 60, &:ip)

  # ─── Blocklist ──────────────────────────────────
  blocklist('block bad actors') do |req|
    # Implement IP blocklist if needed
    false
  end

  # ─── Response ───────────────────────────────────
  self.throttled_responder = lambda do |env|
    [
      429,
      { 'Content-Type' => 'application/json' },
      [{ success: false, message: 'Too many requests. Please try again later.', code: 'RATE_LIMITED' }.to_json]
    ]
  end
end