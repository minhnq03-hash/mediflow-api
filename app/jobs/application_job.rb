# ❌ Mặc định Rails - chưa config Sidekiq
class ApplicationJob < ActiveJob::Base
end

# ✅ FIX
class ApplicationJob < ActiveJob::Base
  queue_as :default

  retry_on StandardError, wait: :polynomially_longer, attempts: 3
  discard_on ActiveJob::DeserializationError

  around_perform do |job, block|
    Rails.logger.info "[Job] Starting #{job.class.name} | ID: #{job.job_id}"
    block.call
    Rails.logger.info "[Job] Completed #{job.class.name} | ID: #{job.job_id}"
  rescue StandardError => e
    Rails.logger.error "[Job] Failed #{job.class.name}: #{e.message}"
    raise
  end
end