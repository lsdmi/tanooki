# frozen_string_literal: true

module Books
  # Replaces iframe / video / embed with a short offline stub (+ optional chapter link).
  class EpubMediaPlaceholders
    MEDIA_CSS = 'iframe, video, embed, object'
    PLACEHOLDER_CLASS = 'epub-media-placeholder'

    def self.call(html, chapter_url: nil)
      new(html, chapter_url:).call
    end

    def initialize(html, chapter_url: nil)
      @html = html.to_s
      @chapter_url = chapter_url.presence
    end

    def call
      return @html unless @html.match?(/<(?:iframe|video|embed|object)\b/i)

      fragment = Nokogiri::HTML5.fragment(@html)
      nodes = fragment.css(MEDIA_CSS)
      return @html if nodes.empty?

      nodes.each { |node| node.replace(placeholder_node(fragment)) }
      fragment.to_html
    end

    private

    def placeholder_node(fragment)
      # span (not p): media often sits inside a paragraph; a nested <p> fails EPUBCheck.
      node = fragment.document.create_element('span', class: PLACEHOLDER_CLASS)
      if @chapter_url
        link = fragment.document.create_element('a', label, href: @chapter_url)
        node.add_child(link)
      else
        node.content = label
      end
      node
    end

    def label
      I18n.t('books.epub.media_placeholder')
    end
  end
end
