# frozen_string_literal: true

module Search
  class NormalizeQuery
    COMBINING_MARKS_REGEX = /[\u0300-\u036f]/.freeze

    def self.call(text)
      raw = text.to_s.dup
      return '' if raw.blank?

      raw = raw.encode('UTF-8', invalid: :replace, undef: :replace, replace: '')
      raw = raw.unicode_normalize(:nfd)
      raw = raw.tr('đĐ', 'dD')
      raw = raw.gsub(COMBINING_MARKS_REGEX, '')

      raw.downcase
         .gsub(/[^a-z0-9\s]/, ' ')
         .gsub(/\s+/, ' ')
         .strip
    rescue StandardError
      text.to_s.downcase
          .gsub(/[^[:alnum:]\s]/, ' ')
          .gsub(/\s+/, ' ')
          .strip
    end
  end
end