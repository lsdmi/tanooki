# frozen_string_literal: true

module AnnualAwards
  # One award per genre, from active subscriptions in the period. Rules agreed on 2026-12-07:
  #   - the genre needs MIN_FICTIONS fictions without 18+;
  #   - the leader needs MIN_LEADER_SUBSCRIPTIONS subscriptions, except in ORIGINAL_SLUG (Авторське), which is exempt;
  #   - the leader must beat the runner-up by MIN_GAP (a lone candidate always passes the gap);
  #   - one fiction takes at most one genre award. Genres choose by their unrestricted gap, largest first.
  #     A genre whose leader is already taken moves on to the next candidate, and its gap is measured again.
  #   - EXCLUDED_SLUGS (explicit-content markers and sport) never get an award.
  class GenreLeaders
    MIN_FICTIONS = 15
    MIN_LEADER_SUBSCRIPTIONS = 20
    MIN_GAP = 0.2
    ORIGINAL_SLUG = 'original'
    EXCLUDED_SLUGS = (Genre::EXPLICIT_CONTENT_SLUGS + %w[sport]).freeze

    Candidate = Data.define(:fiction, :subscriptions)
    Award = Data.define(:genre, :fiction, :subscriptions, :runner_up_subscriptions)

    def initialize(period:)
      @period = period
    end

    def call
      rankings = rankings_by_genre
      order = rankings.keys.sort_by { |genre| [-lead(*rankings[genre].first(2)), genre.id] }
      choose(order, rankings)
    end

    private

    def choose(order, rankings)
      taken = Set.new
      order.filter_map do |genre|
        leader, runner_up = rankings[genre].reject { |candidate| taken.include?(candidate.fiction.id) }
        next unless leader && eligible?(genre, leader, runner_up)

        taken << leader.fiction.id
        build_award(genre, leader, runner_up)
      end
    end

    def build_award(genre, leader, runner_up)
      Award.new(genre:, fiction: leader.fiction, subscriptions: leader.subscriptions,
                runner_up_subscriptions: runner_up&.subscriptions)
    end

    def eligible?(genre, leader, runner_up)
      subscriptions_ok = genre.slug == ORIGINAL_SLUG || leader.subscriptions >= MIN_LEADER_SUBSCRIPTIONS
      subscriptions_ok && lead(leader, runner_up) >= MIN_GAP
    end

    # Relative lead of the leader over the runner-up. With no runner-up the lead is unbounded.
    def lead(leader, runner_up = nil)
      return Float::INFINITY if runner_up.nil?

      leader.subscriptions.fdiv(runner_up.subscriptions) - 1
    end

    def rankings_by_genre
      subscriptions = subscriptions_by_fiction
      return {} if subscriptions.empty?

      fictions = VisibleFictions.relation.where(id: subscriptions.keys).index_by(&:id)
      candidates = candidates_by_genre(subscriptions, fictions)
      candidates.transform_values { |list| sort_candidates(list) }
    end

    def candidates_by_genre(subscriptions, fictions)
      genres = awardable_genres
      candidates = Hash.new { |hash, genre| hash[genre] = [] }
      fiction_genre_links(fictions.keys).each do |fiction_id, genre_id|
        next unless genres[genre_id]

        candidates[genres[genre_id]] << Candidate.new(fictions.fetch(fiction_id), subscriptions.fetch(fiction_id))
      end
      candidates
    end

    def sort_candidates(list)
      list.sort_by { |candidate| [-candidate.subscriptions, candidate.fiction.created_at, candidate.fiction.id] }
    end

    def subscriptions_by_fiction
      ReadingProgress.where(status: :active, created_at: @period.range).group(:fiction_id).count
    end

    def fiction_genre_links(fiction_ids)
      FictionGenre.where(fiction_id: fiction_ids).distinct.pluck(:fiction_id, :genre_id)
    end

    # The MIN_FICTIONS pool counts fictions without 18+ (rule from 2026-12-07). 18+ fictions can still lead a genre.
    def awardable_genres
      pool = VisibleFictions.relation.not_eighteen.select(:id)
      counts = FictionGenre.where(fiction_id: pool).group(:genre_id).distinct.count(:fiction_id)
      genre_ids = counts.filter_map { |genre_id, count| genre_id if count >= MIN_FICTIONS }
      Genre.where(id: genre_ids).reject { |genre| EXCLUDED_SLUGS.include?(genre.slug) }.index_by(&:id)
    end
  end
end
