# frozen_string_literal: true

module Bookshelves
  # JSON options for fiction search on bookshelf forms (avoids loading all fictions).
  class FictionSearch
    LIMIT = 30

    class << self
      def call(query:)
        stripped = query.to_s.strip
        scope = Fiction.includes(cover_attachment: :blob).order(:title)

        if stripped.present?
          pattern = "%#{ActiveRecord::Base.sanitize_sql_like(stripped)}%"
          scope = scope.where(
            'title LIKE :q OR alternative_title LIKE :q OR english_title LIKE :q OR author LIKE :q',
            q: pattern
          )
        end

        scope.limit(LIMIT).map { |fiction| option_for(fiction) }
      end

      private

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

        Rails.application.routes.url_helpers.rails_blob_path(fiction.cover, only_path: true)
      end
    end
  end
end
