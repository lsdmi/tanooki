# frozen_string_literal: true

module Books
  # Adds a manifest asset without putting it on the spine (GEPUB's +ordered+ block
  # would otherwise turn every image into a page).
  module EpubManifestOnly
    module_function

    def add!(book, href, content:)
      item = book.add_item(href, content: content)
      exclude_from_spine!(book, item)
      item
    end

    def exclude_from_spine!(book, item)
      spine = book.instance_variable_get(:@package)&.spine
      return unless spine

      spine.remove_with_idlist([item.id])
    end

    def set_linear!(book, item, value)
      spine = book.instance_variable_get(:@package)&.spine
      return unless spine

      ref = spine.itemref_by_id[item.id]
      ref.linear = value if ref
    end
  end
end
