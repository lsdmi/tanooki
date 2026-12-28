# frozen_string_literal: true

module Audiobooks
  # Flat narration text from chapter HTML: work title, reader credit, chapter title, then paragraphs.
  # Stored `.explanation`, footnotes, and translator-note lines stay out.
  # Paragraph color from Word and in-story system windows stay in: the reader
  # restyles every text color as `.explanation`, and dropping those would wipe the chapter.
  class NarrationText
    EMPTY_REASON = 'порожній текст після очистки'
    BLOCK_TAGS = %w[p h1 h2 h3 h4 h5 h6 li blockquote div figcaption pre td th].freeze
    DROP_CSS = [
      'img', 'picture', 'source', 'svg', 'video', 'audio', 'iframe', 'script', 'style',
      'action-text-attachment', '.explanation', 'section.footnotes', '.footnotes',
      'aside.footnote', '[role="doc-footnote"]', 'sup.footnote-ref'
    ].freeze
    FOOTNOTE_NOTE = /\A\(\d+\)/
    TRANSLATOR_NOTE = %r{
      \A(?:
        прим\.?\s*пер(?:екладача)?\.?
        | примітк[аи]\s*:
        | примітк[аи]\s+перекладач
        | від\s+перекладача
        | translator'?s?\s+notes?
        | t/n\b
      )
    }ix
    SEPARATOR = /\A[-–—*_=]+\z/
    READER_CREDIT = 'Читає В’ячеслав Скорик для Баки.'

    def self.call(chapter)
      new(chapter).call
    end

    def initialize(chapter)
      @chapter = chapter
    end

    def call
      body = paragraphs
      return '' if body.empty?

      (header + body).join("\n\n")
    end

    private

    def header
      [
        spoken_line(@chapter.fiction_title),
        READER_CREDIT,
        spoken_line(@chapter.display_title)
      ]
    end

    def spoken_line(text)
      line = text.to_s.strip
      return line if line.blank? || line.match?(/[.!?…]\z/)

      "#{line}."
    end

    def paragraphs
      fragment = prepared_fragment
      blocks = fragment.css(BLOCK_TAGS.join(',')).select { |node| leaf_block?(node) }
      texts = blocks.flat_map { |node| paragraph_lines(node) }
      return texts if texts.any?

      paragraph_lines_from(fragment.text)
    end

    def prepared_fragment
      fragment = stripped_fragment
      drop_footnote_paragraphs(fragment)
      fragment.css('figcaption, figure').each { |node| node.remove if clean_text(node.text).blank? }
      fragment
    end

    def stripped_fragment
      html = Chapters::ReaderContentHtml.normalize(source_html)
      fragment = Nokogiri::HTML5.fragment(html)
      fragment.css(DROP_CSS.join(',')).each(&:remove)
      html = UserContent::ExplanationNotes.call(fragment.to_html)
      Nokogiri::HTML5.fragment(html)
    end

    def source_html
      stored = @chapter.content_html
      stored.presence || @chapter.content.to_s
    end

    def drop_footnote_paragraphs(fragment)
      fragment.css('em.explanation, i.explanation').each do |node|
        node.remove if node.text.squish.match?(FOOTNOTE_NOTE)
      end
    end

    def leaf_block?(node)
      node.css(BLOCK_TAGS.join(',')).empty?
    end

    def paragraph_lines(node)
      node.css('br').each { |br| br.replace("\n") }
      paragraph_lines_from(node.text)
    end

    def paragraph_lines_from(text)
      skipping_note = false
      clean_text(text).split("\n").filter_map do |line|
        line = line.strip
        next if line.blank? || line.match?(SEPARATOR)

        skipping_note ||= line.match?(TRANSLATOR_NOTE)
        next if skipping_note

        line
      end
    end

    def clean_text(text)
      text.to_s.tr("\u00A0", ' ').gsub(/[ \t]+/, ' ').gsub(/ *\n */, "\n").strip
    end
  end
end
