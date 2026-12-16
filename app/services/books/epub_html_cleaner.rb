# frozen_string_literal: true

module Books
  # Strips export-only noise from chapter HTML (Action Text view annotations, empty comments).
  # Does not rewrite stored content in the database.
  class EpubHtmlCleaner
    # Development +action_view.annotate_rendered_view_with_filenames+ wraps rendered
    # Action Text in BEGIN/END comments; those must not ship in the EPUB.
    HTML_COMMENT = /<!--.*?-->/m
    # Presentational HTML4 attrs rejected by EPUB 3 / XHTML content docs.
    OBSOLETE_ATTR = /\s+(?:align|bgcolor|valign)\s*=\s*("[^"]*"|'[^']*'|[^\s>]+)/i

    def self.call(html)
      html.to_s.gsub(HTML_COMMENT, '').gsub(OBSOLETE_ATTR, '')
    end
  end
end
