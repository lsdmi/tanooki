# frozen_string_literal: true

module AnnualAwards
  # Shapes the stored or live summary for the year page. Covers and avatars are loaded in two queries, not per row.
  # A section with no rows is left out by the view, never shown as zero.
  class PagePresenter
    include Rails.application.routes.url_helpers

    Row = Data.define(:title, :href, :metric, :record, :adult, :blur, :rank)
    GenreAward = Data.define(:genre_name, :genre_slug, :row) do
      # «Авторське» is the homegrown genre: it gets the Ukrainian flag so it reads as Ukrainian work at a glance.
      def label = genre_slug == 'original' ? "🇺🇦 #{genre_name}" : genre_name
    end
    Stat = Data.define(:count, :label)
    STAT_KEYS = %w[
      chapters_count new_fictions_count active_teams_count reads_count
      thanks_count reviews_count comments_count new_users_count
    ].freeze

    attr_reader :year

    # `blur_adult` is true for viewers who have not acknowledged adult content: their 18+ covers are blurred.
    def initialize(summary, blur_adult:)
      @summary = summary
      @year = summary['year']
      @blur_adult = blur_adult
      @fictions = Fiction.includes(cover_attachment: :blob).where(id: fiction_ids).index_by(&:id)
      @scanlators = Scanlator.includes(avatar_attachment: :blob).where(id: team_ids).index_by(&:id)
    end

    def stats
      @stats ||= STAT_KEYS.filter_map do |key|
        count = @summary.dig('totals', key).to_i
        next unless count.positive?

        Stat.new(count:, label: I18n.t("annual_awards.stats.#{key.delete_suffix('_count')}", count:))
      end
    end

    def team_rows
      @team_rows ||= @summary['team_leaders'].each_with_index.map do |entry, index|
        team_row(entry, index + 1)
      end
    end

    def fiction_rows
      @fiction_rows ||= @summary['fiction_leaders'].each_with_index.map do |entry, index|
        fiction_row(entry, index + 1, metric: nil)
      end
    end

    def genre_awards
      @genre_awards ||= @summary['genre_awards'].map { |award| genre_award(award) }
    end

    def category_awards
      @category_awards ||= [debut_award, *genre_awards].compact
    end

    def new_fiction_rows
      @new_fiction_rows ||= @summary.dig('new_fictions', 'top').each_with_index.map do |entry, index|
        fiction_row(entry, index + 1, metric: nil)
      end
    end

    def empty?
      stats.empty? && team_rows.empty? && fiction_rows.empty? && category_awards.empty?
    end

    def other_years
      @other_years ||= Period.closed_years.reject { |closed_year| closed_year == year }
    end

    private

    def team_row(entry, rank)
      record = @scanlators[entry['id']]
      metric = I18n.t('annual_awards.metric.team', count: entry['chapters_count'], year:)
      build_row(entry, record, rank:, metric:, href: (scanlator_path(entry['slug']) if record))
    end

    def fiction_row(entry, rank, metric:)
      record = @fictions[entry['id']]
      build_row(entry, record, rank:, metric:, href: (fiction_path(entry['slug']) if record))
    end

    def genre_award(award)
      GenreAward.new(genre_name: award.dig('genre', 'name'), genre_slug: award.dig('genre', 'slug'),
                     row: fiction_row(award['fiction'], nil, metric: nil))
    end

    def debut_award
      entry = @summary.dig('new_fictions', 'top')&.first
      return unless entry

      GenreAward.new(genre_name: I18n.t('annual_awards.sections.debut'), genre_slug: 'debut',
                     row: fiction_row(entry, nil, metric: nil))
    end

    # Teams carry no `adult` flag, so only fiction entries can blur.
    def build_row(entry, record, rank:, metric:, href:)
      adult = entry['adult'] == true
      Row.new(title: entry['title'], href:, metric:, record:, adult:,
              blur: adult && @blur_adult && record.present?, rank:)
    end

    def fiction_ids
      entries = @summary['fiction_leaders'] + (@summary.dig('new_fictions', 'top') || []).first(1) +
                @summary['genre_awards'].pluck('fiction')
      entries.pluck('id').uniq
    end

    def team_ids
      @summary['team_leaders'].pluck('id')
    end
  end
end
