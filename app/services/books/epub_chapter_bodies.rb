# frozen_string_literal: true

module Books
  # Loads chapter HTML for EPUB export without Action Text rendering overhead.
  module EpubChapterBodies
    def self.raw_html(chapter)
      rich_text = ActionText::RichText.find_by(
        record_type: chapter.class.name,
        record_id: chapter.id,
        name: 'content'
      )
      return '' unless rich_text

      # +body.to_s+ renders the Action Text partial (and in development injects
      # filename annotation comments). Read the stored fragment instead.
      rich_text.read_attribute_before_type_cast(:body).to_s
    end
  end
end
