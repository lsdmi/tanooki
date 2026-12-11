# frozen_string_literal: true

module Publications
  # Renders a publication's body for the reader. The rich-text editor often leaves empty trailing blocks
  # (`<div>&nbsp;</div>`), nested inside wrapper divs, which add visible space under the last paragraph.
  # Those are dropped here; anything with real text or media stops the trim.
  module BodyHelper
    BLANK_BLOCKS = %w[div p br figure span].freeze
    BLANK_CHARS = /[[:space:]\u00a0]/

    def publication_body_html(publication)
      html = UserContent::ExplanationNotes.html_for(publication.description)
      return html if html.blank?

      fragment = Nokogiri::HTML5.fragment(html.to_s)
      remove_trailing_blank_nodes(fragment)

      ActiveSupport::SafeBuffer.new(fragment.to_html)
    end

    private

    # Walks the tree from its end. Children are visited before their parents, so an emptied wrapper
    # is removed on the way up. The first node with content (text, image, embed) ends the walk.
    def remove_trailing_blank_nodes(fragment)
      document_order(fragment).reverse_each do |node|
        if node.text?
          break unless node.text.gsub(BLANK_CHARS, '').empty?

          node.remove
        elsif BLANK_BLOCKS.include?(node.name)
          node.remove if node.children.empty?
        else
          break
        end
      end
    end

    # Pre-order list of every node below `node`, so reversing it visits a node's last descendants first.
    def document_order(node)
      node.children.flat_map { |child| [child, *document_order(child)] }
    end
  end
end
