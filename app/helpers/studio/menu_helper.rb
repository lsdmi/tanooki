# frozen_string_literal: true

module Studio
  # Sidebar / tab strip entries for the studio area (+id+, +slug+, +label+, +icon+ origami name).
  module MenuHelper
    include OrigamiIconsHelper

    # Grouped rail: quick access at top, then work, community, personal, and the game as its own block.
    MENU_ITEMS = [
      # Top quick-access item has no group label.
      { id: 'notifications', slug: 'inbox', label: 'Вхідні', icon: :inbox, group: nil },
      { id: 'writings', slug: 'works', label: 'Твори', icon: :book_open, group: 'Робота' },
      { id: 'blogs', slug: 'posts', label: 'Публікації', icon: :publications, group: 'Робота' },
      { id: 'bookshelves', slug: 'shelves', label: 'Полиці', icon: :library, group: 'Робота' },
      { id: 'epub_exports', slug: 'exports', label: 'EPUB', icon: :epub_exports, group: 'Робота' },
      { id: 'teams', slug: 'teams', label: 'Команди', icon: :teams, group: 'Спільнота' },
      { id: 'profile', slug: 'profile', label: 'Профіль', icon: :profile, group: 'Особисте' },
      { id: 'shop', slug: 'shop', label: 'Магазин', icon: :shop, group: 'Особисте' },
      { id: 'settings', slug: 'settings', label: 'Налаштування', icon: :settings, group: 'Особисте' },
      { id: 'access', slug: 'access', label: 'Доступ', icon: :access, group: 'Особисте' },

      { id: 'pokemons', slug: 'pokemons', label: 'Покемони', icon: :pokemons, group: 'Гра' }
    ].freeze

    def studio_menu_items
      count = studio_paragraph_reports_badge_count
      MENU_ITEMS.map do |item|
        next item unless item[:id] == 'notifications'

        item.merge(badge: (count if count&.positive?))
      end
    end

    def studio_menu_groups
      studio_menu_items.group_by { |item| item[:group] }.map do |label, items|
        { label:, items: }
      end
    end

    def studio_tab_icon(item, classes = 'size-5 shrink-0')
      studio_origami_icon(item[:icon], classes)
    end

    def studio_paragraph_reports_badge_count
      return unless ParagraphReportsAccess.allowed?(current_user)

      ParagraphReports::InboxCollector.new(current_user).open_count
    end
  end
end
