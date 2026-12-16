# frozen_string_literal: true

module Books
  # Builds GEPUB +add_tocdata+ entries: flat list, or Том → розділи when several volumes.
  class EpubToc
    def self.apply!(book, chapters:, chapter_hrefs:, volume_hrefs: {})
      new(book, chapters, chapter_hrefs, volume_hrefs).apply!
    end

    def self.nested?(chapters)
      nonzero_volumes(chapters).size > 1
    end

    def self.nonzero_volumes(chapters)
      Array(chapters).filter_map { |chapter| volume_key(chapter.volume_number) }.uniq
    end

    # Canonical hash key so Integer / Float / BigDecimal volume numbers match.
    def self.volume_key(volume_number)
      return nil unless volume_number&.nonzero?

      value = volume_number.to_d
      value == value.to_i ? value.to_i : value
    end

    def self.volume_label(volume_number)
      "Том #{Chapters::Formatting.format_decimal(volume_number)}"
    end

    def self.normalize_volume_hrefs(volume_hrefs)
      (volume_hrefs || {}).each_with_object({}) do |(volume, href), map|
        key = volume_key(volume)
        map[key] = href if key
      end
    end

    def initialize(book, chapters, chapter_hrefs, volume_hrefs = {})
      @book = book
      @chapters = Array(chapters)
      @chapter_hrefs = chapter_hrefs
      @volume_hrefs = self.class.normalize_volume_hrefs(volume_hrefs)
    end

    def apply!
      @book.add_tocdata(entries)
      @book
    end

    private

    def entries
      nested? ? nested_entries : flat_entries
    end

    def nested?
      self.class.nested?(@chapters)
    end

    def flat_entries
      @chapters.map { |chapter| entry(chapter, level: 1) }
    end

    def nested_entries
      @chapters.chunk { |chapter| self.class.volume_key(chapter.volume_number) }.flat_map do |volume, group|
        volume_chunk_entries(volume, group)
      end
    end

    def volume_chunk_entries(volume, group)
      return group.map { |chapter| entry(chapter, level: 1) } unless volume

      volume_link = @volume_hrefs[volume] || href(group.first)
      [
        { link: volume_link, text: self.class.volume_label(volume), level: 1 }
      ] + group.map { |chapter| entry(chapter, level: 2) }
    end

    def entry(chapter, level:)
      { link: href(chapter), text: EpubChapterHtml.title(chapter), level: }
    end

    def href(chapter)
      @chapter_hrefs.fetch(chapter.id)
    end
  end
end
