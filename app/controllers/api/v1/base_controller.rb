# frozen_string_literal: true

module Api
  module V1
    class BaseController < ApplicationController
      include Pagy::Backend

      before_action :log_request

      private

      def log_request
        Rails.logger.info(
          "[API] #{request.method} #{request.path} | " \
          "User: #{current_user&.id} | " \
          "IP: #{request.remote_ip} | " \
          "Params: #{filtered_params}"
        )
      end

      def filtered_params
        request.parameters
               .except('controller', 'action', 'format')
               .to_s
               .truncate(200)
      end
    end
  end
end