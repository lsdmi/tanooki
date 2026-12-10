# frozen_string_literal: true

module Fictions
  # «Відзнаки та нагороди» (Figma 10089:11784): genre badges where the fiction is in the top 10, best rank first.
  # Genres without badge artwork are skipped; no card when none are left.
  class HonorsCardComponent < ViewComponent::Base
    include AboutCardStyles
    include Fictions::FormattingHelper
    include Layout::TurboDriveHelper

    MAX_BADGES = 4
    Badge = Data.define(:label, :rank, :slug, :href)

    def initialize(ranks:, fiction: nil, user: nil)
      super()
      @ranks = ranks
      @fiction = fiction
      @user = user
    end

    def render?
      badges.any?
    end

    private

    def badges
      @badges ||= (contest_badges + genre_badges).first(MAX_BADGES)
    end

    def contest_badges
      return [] unless @fiction && Contests::PublicAccess.surfaces_visible?(@user)

      Contests::PlaceBadges.new(@fiction).call.map do |badge|
        Badge.new(label: badge.label, rank: badge.place, slug: badge.slug, href: badge.href)
      end
    end

    def genre_badges
      @ranks.filter_map do |genre_name, rank|
        slug = genre_badge_slug(genre_name)
        next unless badge_asset_available?(slug)

        Badge.new(label: genre_name, rank:, slug:, href: helpers.fiction_genre_fictions_path(slug))
      end
    end

    def rank_classes(rank)
      tone = rank == 1 ? 'text-amber-700 dark:text-amber-300' : 'text-amber-600 dark:text-amber-400'
      "hub-hero-title text-xl/none font-normal tabular-nums #{tone}"
    end
  end
end
