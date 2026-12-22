# frozen_string_literal: true

# Profile page data loaders for {User}.
module UserProfile
  extend ActiveSupport::Concern

  def profile_show_assignments
    {
      recent_publications: profile_recent_publications,
      user_scanlators: scanlators.includes(avatar_attachment: :blob),
      recent_comments: profile_recent_comments,
      recent_readings: profile_recent_readings,
      user_bookshelves: profile_featured_bookshelves
    }
  end

  def profile_recent_publications
    publications.published.includes(cover_attachment: :blob).weekly.recent.limit(3)
  end

  def profile_recent_comments
    records = comments.order(created_at: :desc).includes(:commentable).limit(3).load
    chapters = records.filter_map { |comment| comment.commentable if comment.commentable.is_a?(Chapter) }
    return records if chapters.empty?

    # Chapter titles read fiction; a polymorphic includes(:commentable) does not load it.
    ActiveRecord::Associations::Preloader.new(records: chapters, associations: :fiction).call
    records
  end

  def profile_recent_readings
    readings.includes(fiction: { cover_attachment: :blob }, chapter: {}).order(updated_at: :desc).limit(4)
  end

  def profile_featured_bookshelves
    bookshelves.most_viewed.limit(1)
  end

  def profile_pokemon_stats
    completion = Pokemons::Dex.completion(self)
    {
      pokemon_count: completion.caught,
      total_pokemon: completion.total,
      victories: battle_victory_count,
      total_battles: battle_total_count,
      user_rating: dex_leader_rank,
      badges: profile_badges
    }
  end

  # Raid and season marks, oldest first, by the day each one was awarded.
  def profile_badges
    raids = pokemon_raid_badges.includes(:pokemon).map { |badge| [:raid, badge, badge.created_at] }
    seasons = season_results.includes(:pokemon_season).map { |result| [:season, result, result.created_at] }
    (raids + seasons).sort_by { |(_, _, at)| at }.map { |(kind, record, _)| [kind, record] }
  end

  def battle_victory_count
    PokemonBattle.where(winner_id: id).count
  end

  def battle_total_count
    PokemonBattle.involving(self).count
  end

  def dex_leader_rank
    Pokemons::DexLeaderboard.new.rank_for(self)
  end
end
