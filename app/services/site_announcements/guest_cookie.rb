# frozen_string_literal: true

module SiteAnnouncements
  # Signed cookie of dismissed announcement ids for guests. Values expire with the campaign ends_at in the UI layer;
  # the cookie itself lives a year and is pruned to known ids when read.
  module GuestCookie
    KEY = :dismissed_site_announcements
    MAX_IDS = 20

    module_function

    def read(cookies)
      raw = cookies.signed[KEY]
      Array(raw).map(&:to_i).select(&:positive?).uniq.first(MAX_IDS)
    end

    def write(cookies, ids)
      cookies.signed[KEY] = {
        value: Array(ids).map(&:to_i).select(&:positive?).uniq.first(MAX_IDS),
        expires: 1.year.from_now,
        httponly: true,
        same_site: :lax
      }
    end

    def add(cookies, id)
      write(cookies, read(cookies) + [id.to_i])
    end
  end
end
