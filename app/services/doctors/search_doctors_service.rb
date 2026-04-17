# frozen_string_literal: true

module Doctors
  class SearchDoctorsService < ApplicationService
    FALLBACK_SYMPTOM_GROUPS = [
      {
        specialty: 'Internal Medicine',
        keywords: ['noi khoa', 'sot cao', 'dau nhuc', 'met moi', 'choang vang', 'u oai', 'sot', 'cam', 'cum']
      },
      {
        specialty: 'Cardiology',
        keywords: ['tim mach', 'dau nguc', 'tuc nguc', 'hoi hop', 'huyet ap']
      },
      {
        specialty: 'Neurology',
        keywords: ['than kinh', 'dau dau', 'chong mat', 'mat ngu', 'te tay chan', 'run tay']
      },
      {
        specialty: 'Gastroenterology',
        keywords: ['tieu hoa', 'dau bung', 'tieu chay', 'tao bon', 'buon non', 'non mua', 'trao nguoc', 'kho tieu', 'day bung', 'da day', 'non', 'oi']
      },
      {
        specialty: 'Pulmonology',
        keywords: ['ho hap', 'kho tho', 'ho khan', 'ho co dom', 'viem phoi', 'ho']
      },
      {
        specialty: 'Endocrinology',
        keywords: ['noi tiet', 'tieu duong', 'duong huyet', 'tuyen giap']
      },
      {
        specialty: 'Rheumatology',
        keywords: ['co xuong khop', 'dau lung', 'dau khop', 'viem khop', 'vai gay']
      },
      {
        specialty: 'Ophthalmology',
        keywords: ['nhin mo', 'mo mat', 'thi luc', 'dau mat']
      },
      {
        specialty: 'ENT',
        keywords: ['tai mui hong', 'viem hong', 'so mui', 'nghet mui', 'dau tai']
      },
      {
        specialty: 'Dermatology',
        keywords: ['da lieu', 'noi man do', 'di ung', 'nam da', 'ngua', 'mun']
      },
      {
        specialty: 'Dentistry',
        keywords: ['chay mau chan rang', 'dau rang', 'sau rang', 'viem loi', 'rang']
      },
      {
        specialty: 'Psychiatry',
        keywords: ['tam than', 'lo au', 'tram cam', 'cang thang', 'panic']
      },
      {
        specialty: 'Pediatrics',
        keywords: ['tre em', 'em be', 'nhi khoa', 'tre sot', 'be non', 'so sinh', 'tre', 'nhi']
      },
      {
        specialty: 'Gynecology',
        keywords: ['phu khoa', 'kinh nguyet', 'roi loan kinh nguyet', 'huyet trang']
      },
      {
        specialty: 'Obstetrics',
        keywords: ['mang thai', 'thai ky', 'san khoa', 'co thai', 'bau']
      }
    ].freeze

    def initialize(scope:, query:, specialty: nil, min_fee: nil, max_fee: nil, sort_by: nil)
      @scope      = scope
      @query      = query.to_s
      @specialty  = specialty.to_s.presence
      @min_fee    = min_fee
      @max_fee    = max_fee
      @sort_by    = sort_by.to_s.presence || 'rating'
    end

    def call
      normalized_query = Search::NormalizeQuery.call(@query)
      inferred         = @specialty.present? ? nil : infer_specialty(normalized_query)
      target_spec      = @specialty.presence || inferred&.dig(:specialty)

      doctors = @scope
                .active_doctors
                .includes(:user, :department)

      doctors = doctors.by_specialization(target_spec) if target_spec.present?
      doctors = apply_fee_filter(doctors)
      doctors = apply_text_search(doctors, normalized_query, target_spec)
      doctors = sort_records(doctors, normalized_query, target_spec)

      {
        doctors: doctors,
        suggested_specialty: target_spec,
        normalized_query: normalized_query,
        matched_keywords: inferred&.dig(:matched_keywords) || [],
        total_count: doctors.size
      }
    end

    private

    def infer_specialty(normalized_query)
      return nil if normalized_query.blank?

      best = nil

      symptom_groups.each do |group|
        sorted_keywords = group[:keywords].sort_by { |keyword| [-keyword.split.size, -keyword.length] }

        matched_keywords = sorted_keywords.select do |keyword|
          phrase_match?(normalized_query, keyword)
        end

        next if matched_keywords.empty?

        score = matched_keywords.sum do |keyword|
          keyword_tokens = tokenize(keyword)
          exact_bonus = normalized_query == keyword ? 20 : 0
          token_score = keyword_tokens.size * 10
          length_score = keyword.length
          exact_bonus + token_score + length_score
        end

        next if best.present? && best[:score] >= score

        best = {
          specialty: group[:specialty],
          score: score,
          matched_keywords: matched_keywords
        }
      end

      best
    end

    def symptom_groups
      db_groups = SymptomSynonym.active_only
                                .group_by(&:specialty)
                                .map do |specialty, records|
        {
          specialty: specialty,
          keywords: records.map(&:normalized_keyword).uniq
        }
      end

      return db_groups if db_groups.any?

      FALLBACK_SYMPTOM_GROUPS
    end

    def tokenize(text)
      text.to_s.split(/\s+/).reject(&:blank?)
    end

    def phrase_match?(query, phrase)
      query_tokens = tokenize(query)
      phrase_tokens = tokenize(phrase)

      return false if query_tokens.empty? || phrase_tokens.empty?
      return false if phrase_tokens.length > query_tokens.length

      query_tokens.each_cons(phrase_tokens.length).any? do |window|
        window == phrase_tokens
      end
    end

    def apply_fee_filter(scope)
      filtered = scope

      if @min_fee.present?
        filtered = filtered.where('consultation_fee >= ?', @min_fee.to_d)
      end

      if @max_fee.present? && @max_fee.to_s != 'Infinity'
        filtered = filtered.where('consultation_fee <= ?', @max_fee.to_d)
      end

      filtered
    end

    def apply_text_search(scope, normalized_query, target_spec)
      return scope if normalized_query.blank?
      return scope if target_spec.present?

      scope.search_doctors(normalized_query)
    end

    def sort_records(scope, normalized_query, target_spec)
      case @sort_by
      when 'experience'
        scope.order(years_of_experience: :desc, updated_at: :desc)
      when 'price_asc'
        scope.order(consultation_fee: :asc, updated_at: :desc)
      when 'price_desc'
        scope.order(consultation_fee: :desc, updated_at: :desc)
      when 'rating'
        scope.order(
          average_rating_cached: :desc,
          total_ratings_cached: :desc,
          years_of_experience: :desc,
          updated_at: :desc
        )
      else
        if target_spec.present?
          scope.order(
            average_rating_cached: :desc,
            total_ratings_cached: :desc,
            years_of_experience: :desc,
            updated_at: :desc
          )
        elsif normalized_query.present?
          scope.order(
            average_rating_cached: :desc,
            total_ratings_cached: :desc,
            years_of_experience: :desc,
            updated_at: :desc
          )
        else
          scope.order(
            average_rating_cached: :desc,
            total_ratings_cached: :desc,
            years_of_experience: :desc,
            updated_at: :desc
          )
        end
      end
    end
  end
end