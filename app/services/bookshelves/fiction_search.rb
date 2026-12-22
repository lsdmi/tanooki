# frozen_string_literal: true

module Bookshelves
  # JSON options for fiction search on bookshelf forms (avoids loading all fictions).
  class FictionSearch
    LIMIT = 30

    class << self
      def call(query:)
        stripped = query.to_s.strip
        fictions = find_fictions(stripped)
        fictions.map { |fiction| option_for(fiction) }
      end

      private

      def find_fictions(stripped)
        if stripped.length >= Fictions::Search::MIN_QUERY_LENGTH
          records = Fictions::Search.records(
            stripped,
            limit: LIMIT,
            includes: [{ cover_attachment: :blob }]
          )
          return records unless records.nil?
        end

        fallback_scope(stripped).limit(LIMIT)
      end

      def fallback_scope(stripped)
        scope = Fiction.includes(cover_attachment: :blob).order(:title)
        return scope if stripped.blank?

        pattern = "%#{ActiveRecord::Base.sanitize_sql_like(stripped)}%"
        scope.where(
          'title LIKE :q OR alternative_title LIKE :q OR english_title LIKE :q OR author LIKE :q',
          q: pattern
        )
      end

      def option_for(fiction)
        {
          text: fiction.title,
          value: fiction.id.to_s,
          author: fiction.author,
          cover_url: cover_url(fiction)
        }
      end

      def cover_url(fiction)
        return unless fiction.cover.attached?

        Attachments::PublicCdn.url_for(fiction.cover) ||
          Rails.application.routes.url_helpers.rails_blob_path(fiction.cover, only_path: true)
      end
    end
  end
end
