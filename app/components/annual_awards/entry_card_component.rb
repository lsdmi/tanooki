# frozen_string_literal: true

module AnnualAwards
  # Catalog-style vertical card: poster cover (or circular team avatar), podium or nomination badge, title, and metric.
  # A blurred row keeps its title and link; only the cover is blurred (as contests do for 18+ entries).
  class EntryCardComponent < ViewComponent::Base
    include Meta::CoverUrlsHelper

    PODIUM_MEDALS = { 1 => '🏆', 2 => '🥈', 3 => '🥉' }.freeze

    COVER_SHAPE = 'annual-awards-book mx-auto w-[88%] aspect-[2/3] rounded-l-[3px] rounded-r-md'

    NOMINATION_BADGES = {
      debut: 'bg-gradient-to-b from-emerald-500 to-emerald-700 text-white ring-1 ring-white/20',
      original: 'bg-gradient-to-b from-sky-500 to-sky-700 text-white ring-1 ring-white/20'
    }.freeze

    DEFAULT_NOMINATION_BADGE = 'bg-gradient-to-b from-amber-600 to-amber-800 text-white ring-1 ring-white/20'

    # `media` is :cover for fictions and :avatar for teams.
    def initialize(row:, media: :cover, badge_label: nil, badge_tone: nil, stagger_index: nil)
      super()
      @row = row
      @media = media
      @badge_label = badge_label
      @badge_tone = badge_tone
      @stagger_index = stagger_index
    end

    private

    attr_reader :row, :media, :badge_label, :badge_tone, :stagger_index

    def avatar? = media == :avatar

    def article_class
      ['group min-w-0', ('text-center' if avatar?), ('bookshelves-hub-reveal' if stagger_index)].compact.join(' ')
    end

    def article_style
      return unless stagger_index&.positive?

      delay = stagger_index * 50
      "animation-delay: #{delay}ms; --award-stagger: #{delay}ms;"
    end

    def frame_class
      base = 'group/cover relative block overflow-hidden bg-surface-strong ' \
             'transition-[filter,transform] duration-200 ease-out hover:brightness-[1.03] ' \
             'focus:outline-none focus-visible:ring-2 focus-visible:ring-inset focus-visible:ring-brand'
      shape = avatar? ? 'annual-awards-medallion size-full rounded-full' : COVER_SHAPE
      "#{base} #{shape}"
    end

    # A soft shadow separates the medal emoji from the pill color without an extra disc.
    def rank_label
      medal = PODIUM_MEDALS[row.rank]
      return "##{row.rank}" if medal.nil?

      safe_join([content_tag(:span, medal, class: 'mr-1 inline-block align-middle leading-none drop-shadow-sm'),
                 "##{row.rank}"])
    end

    def rank_badge_class
      'pointer-events-none absolute z-10 font-semibold tabular-nums shadow-md ' \
        "#{rank_placement} #{rank_tone} #{medal_class}"
    end

    def medal_class = ('annual-awards-medal' if row.rank && row.rank <= 3)

    def rank_placement
      if avatar?
        'bottom-0 left-1/2 -translate-x-1/2 translate-y-1/2 whitespace-nowrap rounded-full ' \
          'px-2.5 py-1 text-sm ring-2 ring-page'
      else
        ring = row.rank <= 3 ? 'ring-1 ring-black/15' : 'ring-1 ring-white/30 backdrop-blur-sm'
        "left-3 top-0 rounded-b-md px-2.5 py-1 text-xs #{ring}"
      end
    end

    def rank_tone
      case row.rank
      when 1 then 'bg-gradient-to-b from-amber-500 to-amber-700 text-white'
      when 2 then 'token-raw bg-gradient-to-b from-zinc-400 to-zinc-600 text-white'
      when 3 then 'bg-gradient-to-b from-[#c98a4b] to-[#8f5a2c] text-white'
      else 'bg-gradient-to-b from-indigo-500 to-indigo-800 text-white ring-1 ring-white/20'
      end
    end

    def nomination_label
      case badge_tone
      when :debut then "✨ #{badge_label}"
      when :original then badge_label
      else "🏅 #{badge_label}"
      end
    end

    def nomination_badge_class
      tone = NOMINATION_BADGES.fetch(badge_tone, DEFAULT_NOMINATION_BADGE)
      max_width = row.blur ? 'max-w-[calc(100%-4.5rem)]' : 'max-w-[calc(100%-1.5rem)]'
      "pointer-events-none absolute left-3 top-0 z-10 #{max_width} truncate rounded-b-md px-2.5 py-1 " \
        "text-xs font-semibold shadow-md annual-awards-medal #{tone}"
    end

    def adult_badge_class
      'pointer-events-none absolute right-3 top-0 z-10 rounded-b-md px-2.5 py-1 text-xs font-semibold ' \
        'token-raw tabular-nums shadow-md bg-gradient-to-b from-rose-600 to-rose-800 text-white ring-1 ring-white/20'
    end

    def caption_class
      return 'pt-2' if avatar?

      border = row.rank == 1 ? 'border-amber-500' : 'border-amber-500/45'
      "mx-auto mt-4 w-[88%] border-l-2 #{border} pl-2.5"
    end

    def title_class
      if row.rank == 1
        'text-[15px] font-semibold leading-5 text-amber-700 dark:text-amber-300'
      else
        'text-[15px] font-medium leading-5 text-fg'
      end
    end

    def title_link_class
      'line-clamp-2 rounded-md transition-colors hover:text-amber-600 dark:hover:text-amber-400 ' \
        'hover:underline underline-offset-2 focus:outline-none focus-visible:ring-2 focus-visible:ring-amber-500'
    end

    def cover_class
      base = 'absolute inset-0 h-full w-full object-cover transition-transform duration-200 ease-out ' \
             'group-hover/cover:scale-[1.02]'
      row.blur ? "#{base} blur-md scale-105" : base
    end
  end
end
