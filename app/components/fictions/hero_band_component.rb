# frozen_string_literal: true

module Fictions
  # Top of fiction#show (Figma «Hero band» 10088:10422): the cover, badges, title, stats, credits and the main
  # action. Logged-in vs logged-out only changes the actions (Fictions::HeroActionsComponent). The status notice
  # goes in the `notice` slot above the cover.
  class HeroBandComponent < ViewComponent::Base
    include Fictions::FormattingHelper
    include Ui::StrokeIconHelper
    include HeroBandComponentStyles

    renders_one :notice

    def initialize(fiction:, presenter:, user:)
      super()
      @fiction = fiction
      @presenter = presenter
      @user = user
    end

    private

    attr_reader :fiction, :presenter, :user

    def original_title
      [fiction.english_title, fiction.alternative_title].compact_blank.uniq.join(' · ').presence
    end

    def hero_genres
      @hero_genres ||= begin
        by_name = fiction.genres.index_by(&:name)
        slugs = fiction.genres.to_h { |genre| [genre.name, genre.slug] }
        Genre.sort_labels_adult_first(by_name.keys, slugs:).map { |name| by_name[name] }
      end
    end

    def genre_link_class(genre)
      Genre.adult_tag?(genre.name, slug: genre.slug) ? GENRE_LINK_ADULT : GENRE_LINK
    end

    # The language the work was written in, not the one the team translates from (often an English translation).
    def origin_language
      return if fiction.origin.blank? || fiction.nknown?

      t(fiction.origin, scope: 'fictions.hero.origins')
    end

    def rating_text
      count, average = fiction.rating_summary
      return '—' if count.zero?

      t('fictions.hero.stats.rating', average: format('%.1f', average),
                                      ratings: t('fictions.hero.stats.ratings', count:))
    end

    # «5.1т переглядів»: the compact number always takes the genitive plural.
    def views_text
      views = fiction.views.to_i
      return t('fictions.hero.stats.views', count: views) if views < 1000

      t('fictions.hero.stats.views_compact', count: format_view_count(views))
    end

    def stats
      [
        [:views, views_text],
        [:chapters, chapters_text],
        [:bookmarks, t('fictions.hero.stats.bookmarks', count: presenter.bookmarks_total_count)]
      ]
    end

    def chapters_text
      return licensed_chapters_text if license_cut?

      t('fictions.hero.stats.chapters', count: visible_chapter_count)
    end

    def licensed_chapters_text
      t('fictions.hero.stats.chapters_available', available: fiction.license_readable_count,
                                                  count: fiction.license_preview.released_count)
    end

    # Known total on an unfinished translation: readers can see how far the finale still is.
    def chapter_progress?
      return false if fiction.licensed? || fiction.completed_at.present?

      fiction.expected_chapters.to_i > visible_chapter_count
    end

    def chapter_progress_count
      "#{visible_chapter_count} / #{fiction.expected_chapters}"
    end

    def chapter_progress_unit
      t('fictions.hero.stats.chapters_unit', count: fiction.expected_chapters)
    end

    # Public slots only. A chapter on a timer is omitted until it is visible to everyone.
    def visible_chapter_count
      Catalog::ChapterSlots.call(fiction)
    end

    # Something released is no longer readable: past the preview, or all of it after the takedown.
    def license_cut?
      fiction.licensed? && fiction.license_readable_count < fiction.license_preview.released_count
    end

    def scanlators
      @scanlators ||= TeamsByChapters.call(fiction)
    end
  end
end
