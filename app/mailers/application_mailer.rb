# ✅ FIX
class ApplicationMailer < ActionMailer::Base
  default from: ENV.fetch('MAILER_FROM', 'minhnq03@ominext.com')
  layout "mailer"
end