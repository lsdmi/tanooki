# frozen_string_literal: true

module Audiobooks
  # Writes cleaned narration text for one chapter into tmp/audiobooks/inbox.
  class WriteInbox
    def self.call(chapter, dir: default_dir)
      new(chapter, dir:).call
    end

    def self.default_dir
      Rails.root.join('tmp/audiobooks/inbox')
    end

    def self.filename(chapter)
      volume = chapter.volume_number
      volume_part = volume&.nonzero? ? "tom-#{Chapters::Formatting.format_decimal(volume)}-" : ''
      number = Chapters::Formatting.format_decimal(chapter.number)
      "fiction-#{chapter.fiction_id}-#{volume_part}rozdil-#{number}.txt"
    end

    def initialize(chapter, dir:)
      @chapter = chapter
      @dir = Pathname(dir)
    end

    def call
      text = NarrationText.call(@chapter)
      raise ArgumentError, NarrationText::EMPTY_REASON if text.blank?

      @dir.mkpath
      path = @dir.join(self.class.filename(@chapter))
      path.write("#{text}\n")
      path
    end
  end
end
