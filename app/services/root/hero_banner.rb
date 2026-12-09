# frozen_string_literal: true

module Root
  # Picks one hero banner pair for everyone and rotates it daily via Rails.cache.
  # Preview any variant with ?banner=husky_1 (also husky_2, mstv, orv_1, rof) on the home page.
  class HeroBanner
    MOBILE_WIDTH = 1474
    MOBILE_HEIGHT = 1407
    MOBILE_WIDE_WIDTH = 1474
    MOBILE_WIDE_HEIGHT = 936

    SETS = [
      { key: 'default', desktop: 'banner/banner_desktop.webp', mobile: 'banner/banner_mobile_tall.webp',
        theme: { eyebrow: 'text-amber-200', accent: 'from-amber-200 via-amber-300 to-yellow-400',
                 scrim: 'from-zinc-950/75 from-[0%] via-zinc-950/45 via-[45%] to-transparent to-[85%]' } },
      { key: 'husky_1', desktop: 'banner/banner_desktop_husky_1.webp', mobile: 'banner/banner_mobile_tall_husky_1.webp',
        theme: { eyebrow: 'text-rose-200', accent: 'from-rose-200 via-pink-200 to-rose-300',
                 scrim: 'from-slate-950/85 from-[0%] via-slate-950/60 via-[45%] to-transparent to-[85%]' } },
      { key: 'husky_2', desktop: 'banner/banner_desktop_husky_2.webp', mobile: 'banner/banner_mobile_tall_husky_2.webp',
        theme: { eyebrow: 'text-amber-200', accent: 'from-amber-200 via-amber-300 to-yellow-400',
                 scrim: 'from-stone-950/85 from-[0%] via-stone-950/60 via-[45%] to-transparent to-[85%]' } },
      { key: 'mstv', desktop: 'banner/banner_desktop_mstv.webp', mobile: 'banner/banner_mobile_tall_mstv.webp',
        theme: { eyebrow: 'text-orange-200', accent: 'from-amber-200 via-orange-200 to-rose-300',
                 scrim: 'from-stone-950/85 from-[0%] via-stone-950/55 via-[45%] to-transparent to-[85%]' } },
      { key: 'orv_1', desktop: 'banner/banner_desktop_orv_1.webp', mobile: 'banner/banner_mobile_tall_orv_1.webp',
        theme: { eyebrow: 'text-cyan-200', accent: 'from-cyan-200 via-sky-300 to-cyan-400',
                 scrim: 'from-zinc-950/75 from-[0%] via-zinc-950/40 via-[45%] to-transparent to-[85%]' } },
      { key: 'rof', desktop: 'banner/banner_desktop_rof.webp', mobile: 'banner/banner_mobile_tall_rof.webp',
        theme: { eyebrow: 'text-rose-200', accent: 'from-rose-200 via-rose-300 to-amber-200',
                 scrim: 'from-zinc-950/80 from-[0%] via-zinc-950/50 via-[45%] to-transparent to-[85%]' } }
    ].freeze

    CACHE_KEY_PREFIX = 'hero_banner/v1'
    ROTATION_PERIOD = 1.day
    # Banners that share one hero palette, so rotating between them only swaps the artwork.
    ROTATION_KEYS = %w[default husky_2].freeze

    def self.current(preview_key: nil)
      new(preview_key:).current
    end

    def self.cache_key_for(date = Time.zone.today)
      "#{CACHE_KEY_PREFIX}/#{date}"
    end

    def initialize(preview_key: nil)
      @preview_key = preview_key
    end

    def current
      set = if @preview_key.present? && find_set(@preview_key)
              find_set(@preview_key)
            else
              find_set!(daily_key)
            end

      set.merge(mobile_wide: mobile_wide_for(set[:key]))
    end

    def self.mobile_wide_for(key)
      return 'banner/banner_mobile_wide.webp' if key == 'default'

      "banner/banner_mobile_wide_#{key}.webp"
    end

    private

    def mobile_wide_for(key)
      self.class.mobile_wide_for(key)
    end

    def daily_key
      Rails.cache.fetch(self.class.cache_key_for, expires_in: ROTATION_PERIOD) do
        SETS.select { |entry| ROTATION_KEYS.include?(entry[:key]) }.sample[:key]
      end
    end

    def find_set(key)
      SETS.find { |entry| entry[:key] == key }
    end

    def find_set!(key)
      find_set(key) || SETS.first
    end
  end
end
