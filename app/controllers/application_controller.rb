# frozen_string_literal: true

class ApplicationController < ActionController::API
  include Pundit::Authorization

  # ─── Before Actions ────────────────────────────
  before_action :authenticate_user!
  before_action :set_current_user
  before_action :set_request_id

  # ─── Error Handling ────────────────────────────
  rescue_from ActiveRecord::RecordNotFound, with: :not_found
  rescue_from ActiveRecord::RecordInvalid, with: :unprocessable_entity
  rescue_from Pundit::NotAuthorizedError, with: :forbidden
  rescue_from ActionController::ParameterMissing, with: :bad_request

  private

  # ─── Set Current User ──────────────────────────
  def set_current_user
    Current.user = current_user
    Current.ip_address = request.remote_ip
    Current.user_agent = request.user_agent
  end

  # ─── Set Request ID ────────────────────────────
  def set_request_id
    Current.request_id = request.uuid
  end

  # ─── Response Helpers ──────────────────────────
  def render_success(data: nil, message: 'Success', status: :ok, meta: nil)
    response_body = { success: true, message: message }
    response_body[:data] = data if data.present?
    response_body[:meta] = meta if meta.present?

    render json: response_body, status: status
  end

  def render_error(errors:, message: 'Error', status: :unprocessable_entity, code: nil)
    response_body = {
      success: false,
      message: message,
      errors: Array(errors)
    }
    response_body[:code] = code if code.present?

    render json: response_body, status: status
  end

  def render_paginated(collection, serializer:, **options)
    pagy, records = pagy(collection)

    render_success(
      data: serializer.render_as_hash(records, **options),
      meta: pagination_meta(pagy)
    )
  end

  def pagination_meta(pagy)
    {
      current_page: pagy.page,
      total_pages: pagy.pages,
      total_count: pagy.count,
      per_page: pagy.limit
    }
  end

  # ─── Error Handlers ────────────────────────────
  def not_found(exception)
    Rails.logger.warn "[NotFound] #{exception.message} | User: #{current_user&.id} | Path: #{request.path}"
    render_error(
      errors: ['Resource not found'],
      message: 'Not Found',
      status: :not_found,
      code: 'NOT_FOUND'
    )
  end

  def unprocessable_entity(exception)
    Rails.logger.warn "[Unprocessable] #{exception.message}"
    render_error(
      errors: exception.record.errors.full_messages,
      message: 'Validation failed',
      status: :unprocessable_entity,
      code: 'VALIDATION_ERROR'
    )
  end

  def forbidden(exception)
    Rails.logger.warn "[Forbidden] #{exception.message} | User: #{current_user&.id}"
    render_error(
      errors: ['You are not authorized to perform this action'],
      message: 'Forbidden',
      status: :forbidden,
      code: 'FORBIDDEN'
    )
  end

  def bad_request(exception)
    render_error(
      errors: [exception.message],
      message: 'Bad Request',
      status: :bad_request,
      code: 'BAD_REQUEST'
    )
  end
end