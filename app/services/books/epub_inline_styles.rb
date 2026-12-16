# frozen_string_literal: true

module Books
  # Strips inline declarations the ebook stylesheet (or reader) should own.
  class EpubInlineStyles
    STYLE_ATTRIBUTE = /\sstyle\s*=\s*("[^"]*"|'[^']*')/i
    HAS_READER_OWNED_STYLE = /font-family\s*:|font-size\s*:|line-height\s*:|(?<![\w-])color\s*:|(?<![\w-])font\s*:/i
    READER_OWNED_DECLARATION = /(?:\A|;)\s*(?:font(?:-family|-size)?|line-height|color)\s*:\s*[^;]*/i
    HAS_OVERFLOW_STYLE = /white-space\s*:|background(?:-[a-z]+)?\s*:|min-width\s*:|max-width\s*:|mso-/i
    OVERFLOW_DECLARATION = /
      (?:\A|;)\s*(?:white-space|min-width|max-width|background(?:-[a-z]+)?|mso-[\w-]+)\s*:\s*[^;]*
    /ix
    HAS_SPACING_STYLE = /text-indent\s*:|margin(?:-[a-z]+)?\s*:/i
    SPACING_DECLARATION = /(?:\A|;)\s*(?:text-indent|margin(?:-[a-z]+)?)\s*:\s*[^;]*/i

    PASSES = [
      [HAS_READER_OWNED_STYLE, READER_OWNED_DECLARATION],
      [HAS_OVERFLOW_STYLE, OVERFLOW_DECLARATION],
      [HAS_SPACING_STYLE, SPACING_DECLARATION]
    ].freeze

    def self.call(html)
      PASSES.reduce(html.to_s) { |memo, (detector, declaration)| strip(memo, detector, declaration) }
    end

    def self.strip(html, detector, declaration)
      return html unless html.match?(detector)

      html.gsub(STYLE_ATTRIBUTE) do
        quoted = Regexp.last_match(1)
        value = quoted[1..-2]
        next Regexp.last_match(0) unless value.match?(declaration)

        quote = quoted[0]
        cleaned = value.gsub(declaration, '').sub(/\A\s*;\s*/, '').gsub(/;\s*;/, ';').strip.sub(/;\s*\z/, '')
        cleaned.empty? ? '' : %( style=#{quote}#{cleaned}#{quote})
      end
    end
    private_class_method :strip
  end
end
