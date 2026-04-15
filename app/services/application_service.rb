# frozen_string_literal: true

class ApplicationService
  Result = Struct.new(:success?, :data, :errors, keyword_init: true) do
    def failure?
      !success?
    end
  end

  def self.call(...)
    new(...).call
  end

  private

  def success(data: nil)
    Result.new(success?: true, data: data, errors: [])
  end

  def failure(errors:)
    errors_array = Array(errors)
    Rails.logger.warn "[#{self.class.name}] Failed: #{errors_array.join(', ')}"
    Result.new(success?: false, data: nil, errors: errors_array)
  end
end