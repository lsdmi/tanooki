# frozen_string_literal: true

module Books
  # Dublin Core metadata for a GEPUB book built from chapter records.
  class EpubMetadata
    PUBLISHER = 'Бака'

    def self.apply!(book, chapters:, volume_title: nil, fiction_version_at: nil)
      new(chapters:, volume_title:, fiction_version_at:).apply!(book)
    end

    def initialize(chapters:, volume_title: nil, fiction_version_at: nil)
      @chapters = Array(chapters)
      @volume_title = volume_title
      @fiction_version_at = fiction_version_at
    end

    def apply!(book)
      write_identity!(book)
      write_people!(book)
      book.add_date(package_date.utc.iso8601)
      book
    end

    private

    def write_identity!(book)
      fiction = @chapters.first.fiction
      book.identifier = identifier_for(fiction)
      book.title = title_for(fiction)
      book.language = 'uk'
      book.publisher = PUBLISHER
    end

    def write_people!(book)
      fiction = @chapters.first.fiction
      book.add_creator(fiction.author.to_s) if fiction.author.present?
      translator_names.each { |name| book.add_contributor(name, role: 'trl') }
    end

    def title_for(fiction)
      return @volume_title if @volume_title.present?
      return fiction.title if @fiction_version_at

      EpubChapterHtml.title(@chapters.first)
    end

    def identifier_for(fiction)
      base = "#{EpubOrigin::HOST}/fictions/#{fiction.slug}"
      return "#{base}#epub-whole" if @fiction_version_at
      return "#{base}#epub-#{@volume_title.parameterize}" if @volume_title.present?
      return "#{base}#epub-chapter-#{@chapters.first.id}" if @chapters.size == 1

      digest = Digest::SHA256.hexdigest(@chapters.map(&:id).join(','))[0, 12]
      "#{base}#epub-#{digest}"
    end

    def translator_names
      @chapters.flat_map(&:scanlators).filter_map { |scanlator| scanlator.title.presence }.uniq
    end

    def package_date
      @fiction_version_at || Time.current
    end
  end
end
