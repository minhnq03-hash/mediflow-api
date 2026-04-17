# frozen_string_literal: true

module Appointments
  class ListAppointmentsService < ApplicationService
    DEFAULT_PAGE = 1
    DEFAULT_PER_PAGE = 10
    MAX_PER_PAGE = 50

    def initialize(scope:, params:)
      @scope = scope
      @params = params
    end

    def call
      filtered = apply_filters(@scope)
      paginated = apply_pagination(filtered)

      {
        appointments: paginated,
        meta: pagination_meta(filtered, paginated)
      }
    end

    private

    def apply_filters(scope)
      filtered = scope

      filtered = filter_by_tab(filtered)
      filtered = filter_by_status(filtered)
      filtered = filter_by_query(filtered)
      filtered = filter_by_date_range(filtered)

      filtered
    end

    def filter_by_tab(scope)
      case @params[:tab].to_s
      when 'upcoming'
        scope.where(status: %w[pending confirmed])
      when 'past'
        scope.where(status: %w[completed cancelled no_show in_progress])
      else
        scope
      end
    end

    def filter_by_status(scope)
      return scope if @params[:status].blank? || @params[:status].to_s == 'all'

      scope.where(status: @params[:status])
    end

    def filter_by_query(scope)
      query = @params[:q].to_s.strip
      return scope if query.blank?
    
      lowered = "%#{query.downcase}%"
    
      scope.joins(:doctor_profile)
           .joins('INNER JOIN users ON users.id = doctor_profiles.user_id')
           .left_joins(:service_catalog)
           .where(
             <<~SQL.squish,
               LOWER(COALESCE(users.first_name, '') || ' ' || COALESCE(users.last_name, '')) LIKE :query
               OR LOWER(COALESCE(doctor_profiles.specialization, '')) LIKE :query
               OR LOWER(COALESCE(service_catalogs.name, '')) LIKE :query
               OR LOWER(COALESCE(appointments.notes, '')) LIKE :query
             SQL
             query: lowered
           )
    end

    def filter_by_date_range(scope)
      filtered = scope

      if @params[:from_date].present?
        filtered = filtered.where('scheduled_date >= ?', parse_date(@params[:from_date]))
      end

      if @params[:to_date].present?
        filtered = filtered.where('scheduled_date <= ?', parse_date(@params[:to_date]))
      end

      filtered
    end

    def apply_pagination(scope)
      scope.page(page).per(per_page)
    end

    def pagination_meta(full_scope, paginated_scope)
      {
        page: page,
        per_page: per_page,
        total_count: full_scope.count,
        total_pages: paginated_scope.total_pages,
        has_next_page: paginated_scope.next_page.present?
      }
    end

    def page
      value = @params[:page].to_i
      value.positive? ? value : DEFAULT_PAGE
    end

    def per_page
      value = @params[:per_page].to_i
      return DEFAULT_PER_PAGE unless value.positive?

      [value, MAX_PER_PAGE].min
    end

    def parse_date(value)
      Date.parse(value.to_s)
    rescue ArgumentError
      nil
    end
  end
end