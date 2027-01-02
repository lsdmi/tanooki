# frozen_string_literal: true

module Fictions
  # Fragment keys for guest fiction#show; HTTP max-age for guest show and fictions#index.
  module ShowCacheHelper
    include Layout::LayoutFragmentKeysHelper

    GUEST_FRAGMENT_EXPIRY = 15.minutes
    GUEST_HTTP_EXPIRY = 2.minutes

    def guest_fiction_show_fragment_cacheable?
      current_user.nil?
    end

    def guest_fiction_show_fragment_cache_key(fiction, show_presenter)
      key = guest_fiction_show_fragment_parts(fiction, show_presenter)
      key << current_content_filter.fingerprint if current_content_filter.active?
      key << fragment_cache_version_bucket(GUEST_FRAGMENT_EXPIRY)
    end

    def guest_fiction_show_fragment_parts(fiction, show_presenter)
      [
        'fiction_show/v94/guest',
        fiction,
        show_presenter.order,
        I18n.locale,
        (adult_content_acknowledged? if fiction.age_labelled?),
        remembered_chapter_team(fiction),
        fiction.fiction_scanlators.maximum(:updated_at)&.utc&.to_i
      ]
    end

    def remembered_chapter_team(fiction)
      Chapters::TeamChoice.read(cookies, fiction.id)
    end

    def guest_fiction_show_fragment_expires_in
      GUEST_FRAGMENT_EXPIRY
    end
  end
end
