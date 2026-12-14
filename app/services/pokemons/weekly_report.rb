# frozen_string_literal: true

module Pokemons
  # Cheap weekly snapshot for Phase 7: who plays, who reads, and whether players read more.
  # Run with `bin/pokemon-weekly` (local or `bin/prod-db runner`).
  class WeeklyReport
    Week = Data.define(:start_at, :end_at) do
      def label
        "#{start_at.to_date.iso8601} … #{end_at.to_date.iso8601}"
      end
    end

    Snapshot = Data.define(
      :week, :game_players, :battles, :weekly_readers, :readers_who_play,
      :chapters_players, :chapters_non_players, :player_retention, :reader_retention,
      :prior_players, :prior_readers
    )

    def self.call(as_of: Time.zone.today)
      new(as_of:).call
    end

    def initialize(as_of: Time.zone.today)
      @as_of = as_of.to_date
    end

    def call
      current = week_ending(@as_of)
      prior = week_ending(@as_of - 7)
      players = game_player_ids(current)
      readers = weekly_reader_ids(current)
      snapshot_for(current, prior, players, readers)
    end

    def to_markdown(snapshot = call)
      Markdown.render(snapshot)
    end

    # Table body for the weekly markdown report.
    module Markdown
      module_function

      def render(snapshot)
        share = percentage(snapshot.readers_who_play, snapshot.weekly_readers)
        table = rows(snapshot, share).map { |label, value| "| #{label} | #{value} |" }.join("\n")
        <<~MARKDOWN
          # Pokémon weekly report (#{snapshot.week.label})

          | Metric | Value |
          |---|---|
          #{table}

          Players = distinct users with a catch, training, attack, or Studio Pokémon visit in the week.
          Readers = distinct users with a `reading_chapter_reads` row in the week.
          Retention = share of prior-week actives who were active again this week.
        MARKDOWN
      end

      def rows(snapshot, share)
        [
          ['Game players (catch / train / attack / Studio)', snapshot.game_players],
          ['Battles started', snapshot.battles],
          ['Weekly readers (≥1 chapter)', snapshot.weekly_readers],
          ['Readers who also played', "#{snapshot.readers_who_play} (#{share}%)"],
          ['Chapters / reader (players)', snapshot.chapters_players],
          ['Chapters / reader (non-players)', snapshot.chapters_non_players],
          ['7-day retention · players', "#{snapshot.player_retention}% of #{snapshot.prior_players}"],
          ['7-day retention · readers', "#{snapshot.reader_retention}% of #{snapshot.prior_readers}"]
        ]
      end

      def percentage(part, total)
        return 0.0 if total.zero?

        (part.to_f / total * 100).round(1)
      end
    end

    private

    def snapshot_for(current, prior, players, readers)
      overlap = players & readers
      prior_players = game_player_ids(prior)
      prior_readers = weekly_reader_ids(prior)
      Snapshot.new(**counts(current, players, readers, overlap),
                   **retention_fields(prior_players, prior_readers, players, readers),
                   week: current)
    end

    def counts(current, players, readers, overlap)
      {
        game_players: players.size, battles: battle_count(current),
        weekly_readers: readers.size, readers_who_play: overlap.size,
        chapters_players: mean_chapters(overlap, current),
        chapters_non_players: mean_chapters(readers - players, current)
      }
    end

    def retention_fields(prior_players, prior_readers, players, readers)
      {
        player_retention: retention(prior_players, players),
        reader_retention: retention(prior_readers, readers),
        prior_players: prior_players.size, prior_readers: prior_readers.size
      }
    end

    def week_ending(day)
      Week.new(start_at: (day - 6).in_time_zone.beginning_of_day, end_at: day.in_time_zone.end_of_day)
    end

    def game_player_ids(week)
      range = week.start_at..week.end_at
      Set.new(
        profile_ids(:last_catch_at, range) + profile_ids(:last_training_at, range) +
        profile_ids(:last_studio_visit_at, range) +
        PokemonBattle.where(created_at: range).distinct.pluck(:attacker_id)
      )
    end

    def profile_ids(column, range)
      TrainerProfile.where(column => range).pluck(:user_id)
    end

    def weekly_reader_ids(week)
      Set.new(ReadingChapterRead.where(completed_at: week.start_at..week.end_at).distinct.pluck(:user_id))
    end

    def battle_count(week)
      PokemonBattle.where(created_at: week.start_at..week.end_at).count
    end

    def mean_chapters(user_ids, week)
      return 0.0 if user_ids.empty?

      counts = ReadingChapterRead.where(completed_at: week.start_at..week.end_at, user_id: user_ids.to_a)
                                 .group(:user_id).count.values
      counts.empty? ? 0.0 : (counts.sum.to_f / counts.size).round(2)
    end

    def retention(prior_ids, current_ids)
      return 0.0 if prior_ids.empty?

      ((prior_ids & current_ids).size.to_f / prior_ids.size * 100).round(1)
    end
  end
end
