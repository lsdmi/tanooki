# frozen_string_literal: true

module Books
  # Locates the quoted src value inside one <img> tag span of an HTML string.
  class EpubDataUriImageSrc
    def self.bounds(html, tag_start, tag_end)
      new(html, tag_start, tag_end).bounds
    end

    def initialize(html, tag_start, tag_end)
      @html = html
      @tag_start = tag_start
      @tag_end = tag_end
    end

    def bounds
      offset = @tag_start
      while (src_idx = @html.index('src', offset))
        break if src_idx > @tag_end

        result, next_offset = scan_src_at(src_idx)
        return result if result

        offset = next_offset
      end

      nil
    end

    private

    def scan_src_at(src_idx)
      return [nil, src_idx + 3] unless src_attribute?(src_idx)

      found = quoted_value_bounds(src_idx)
      return [nil, src_idx + 3] unless found

      [found, found.last + 1]
    end

    def quoted_value_bounds(src_idx)
      eq_idx = @html.index('=', src_idx)
      quote_idx = eq_idx && @html.index(/["']/, eq_idx)
      return nil unless quote_idx && quote_idx <= @tag_end

      quote = @html[quote_idx]
      value_start = quote_idx + 1
      value_end = @html.index(quote, value_start)
      return nil unless value_end && value_end <= @tag_end

      [value_start, value_end]
    end

    def src_attribute?(src_idx)
      before = src_idx <= @tag_start ? ' ' : @html[src_idx - 1]
      after_idx = src_idx + 3
      return false if after_idx > @tag_end

      after = @html[after_idx]
      before.match?(%r{[\s>/]}) && (after.nil? || after.match?(%r{[\s=/]}))
    end
  end
end
