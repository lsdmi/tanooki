# frozen_string_literal: true

module Studio
  # Known Studio dashboard tabs: stable ids and the partial path used to render each tab body.
  class TabCatalog
    TAB_PARTIALS = {
      'blogs' => 'studio/tabs/blogs',
      'pokemons' => 'studio/tabs/pokemons',
      'teams' => 'studio/tabs/teams',
      'writings' => 'studio/tabs/writings',
      'notifications' => 'studio/tabs/notifications',
      'profile' => 'studio/tabs/profile',
      'shop' => 'studio/tabs/shop',
      'bookshelves' => 'studio/tabs/bookshelves',
      'epub_exports' => 'studio/tabs/epub_exports',
      'settings' => 'studio/tabs/settings',
      'access' => 'studio/tabs/access'
    }.freeze

    # Public URL slugs (/studio/works) mapped to the internal tab ids above. Old ?tab= links keep working.
    SECTION_TABS = {
      'works' => 'writings',
      'posts' => 'blogs',
      'shelves' => 'bookshelves',
      'exports' => 'epub_exports',
      'teams' => 'teams',
      'inbox' => 'notifications',
      'profile' => 'profile',
      'shop' => 'shop',
      'settings' => 'settings',
      'access' => 'access',
      'pokemons' => 'pokemons'
    }.freeze

    # Removed tabs keep old ?tab= links working: the overview became the works list.
    LEGACY_TAB_ALIASES = { 'overview' => 'writings' }.freeze

    def self.normalize_tab_id(tab, fallback: 'blogs')
      id = LEGACY_TAB_ALIASES.fetch(tab.to_s, tab.to_s)
      TAB_PARTIALS.key?(id) ? id : fallback
    end

    def self.section_slugs
      SECTION_TABS.keys
    end

    def self.tab_for_section(slug)
      SECTION_TABS[slug.to_s]
    end

    def self.section_for_tab(tab)
      SECTION_TABS.key(normalize_tab_id(tab))
    end

    def self.partial_for(tab)
      TAB_PARTIALS.fetch(normalize_tab_id(tab))
    end
  end
end
