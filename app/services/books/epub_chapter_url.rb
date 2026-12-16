# frozen_string_literal: true

module Books
  # Canonical public URL for a chapter page (used in EPUB stubs / links).
  class EpubChapterUrl
    def self.call(chapter)
      slug = chapter.try(:slug).presence
      return if slug.blank?

      "#{EpubOrigin::HOST}/chapters/#{slug}"
    end
  end
end
