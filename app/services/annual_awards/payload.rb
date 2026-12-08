# frozen_string_literal: true

module AnnualAwards
  # Turns a Report into a plain JSON-safe hash with string keys. The snapshot stores this hash, and the live path
  # uses the same shape, so the page renders one structure either way.
  class Payload
    def self.build(report)
      new(report).to_h
    end

    def initialize(report)
      @report = report
    end

    def to_h
      {
        year: @report.period.year,
        totals: @report.totals.to_h,
        new_fictions: new_fictions,
        team_leaders: @report.team_leaders.map { |entry| team_leader(entry) },
        fiction_leaders: @report.fiction_leaders.map { |entry| fiction_leader(entry) },
        genre_awards: @report.genre_awards.map { |award| genre_award(award) }
      }.as_json
    end

    private

    def new_fictions
      { count: @report.new_fictions.count, top: @report.new_fictions.top.map { |entry| fiction_leader(entry) } }
    end

    def team_leader(entry)
      scanlator(entry.scanlator).merge(chapters_count: entry.chapters_count)
    end

    def fiction_leader(entry)
      fiction(entry.fiction).merge(subscriptions: entry.subscriptions)
    end

    def genre_award(award)
      {
        genre: { id: award.genre.id, slug: award.genre.slug, name: award.genre.name },
        fiction: fiction(award.fiction),
        subscriptions: award.subscriptions,
        runner_up_subscriptions: award.runner_up_subscriptions
      }
    end

    def fiction(record)
      { id: record.id, slug: record.slug, title: record.title, adult: record.content_rating_eighteen? }
    end

    def scanlator(record)
      { id: record.id, slug: record.slug, title: record.title }
    end
  end
end
