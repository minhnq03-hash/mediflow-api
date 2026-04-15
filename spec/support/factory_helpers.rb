# frozen_string_literal: true

module FactoryHelpers
  def create_user_with_role(role, **attrs)
    user = create(:user, attrs)
    user.add_role(role)
    user
  end
end

RSpec.configure do |config|
  config.include FactoryHelpers
end