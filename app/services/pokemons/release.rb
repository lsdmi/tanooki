# frozen_string_literal: true

module Pokemons
  # Gives up a whole line for candies. Keeps the species seen in the dex; blocks the last party member
  # and a second payout for the same line in the open season.
  class Release
    Result = Data.define(:ok, :notice, :alert) do
      def self.success(notice) = new(ok: true, notice:, alert: nil)
      def self.failure(alert) = new(ok: false, notice: nil, alert:)
    end

    def self.call(user, user_pokemon_id:)
      new(user).call(user_pokemon_id:)
    end

    def self.payout_for(record)
      level = [record.current_level.to_i, 1].max
      rarity_rank = Pokemon::RARITY_LEVELS.fetch(record.pokemon.rarity)
      (Balance::RELEASE_BASE + (rarity_rank * level)).clamp(1, Balance::RELEASE_CANDY_CAP)
    end

    def initialize(user)
      @user = user
    end

    def call(user_pokemon_id:)
      record = @user.user_pokemons.find_by(id: user_pokemon_id)
      return Result.failure(I18n.t('pokemons.release.missing')) if record.nil?
      return Result.failure(I18n.t('pokemons.release.last')) if @user.user_pokemons.count <= 1

      season = PokemonSeason.ensure_open!
      return Result.failure(I18n.t('pokemons.release.already')) if released_this_season?(record, season)

      release!(record, season, self.class.payout_for(record))
    end

    private

    def released_this_season?(record, season)
      PokemonLineRelease.exists?(
        user_id: @user.id, line_root_id: record.line_root_id, pokemon_season_id: season.id
      )
    end

    def release!(record, season, payout)
      @user.trainer_profile.with_lock do
        return Result.failure(I18n.t('pokemons.release.already')) if released_this_season?(record, season)
        return Result.failure(I18n.t('pokemons.release.last')) if @user.user_pokemons.count <= 1

        finish_release!(record, season, payout)
      end
    end

    def finish_release!(record, season, payout)
      name = record.pokemon_name
      species_id = record.pokemon_id
      line_root_id = record.line_root_id
      scrub_teams!(record.id)
      mark_seen!(species_id)
      record.destroy!
      record_release!(line_root_id, season, payout)
      Result.success(release_notice(name, payout))
    end

    def record_release!(line_root_id, season, payout)
      PokemonLineRelease.create!(
        user_id: @user.id, line_root_id:, pokemon_season_id: season.id, candies: payout
      )
      return unless payout.positive?

      Candies::Grant.call(@user, amount: payout, reason: 'release', source: season, profile: @user.trainer_profile)
    end

    def release_notice(name, payout)
      if payout.positive?
        I18n.t('pokemons.release.done', name:, count: payout)
      else
        I18n.t('pokemons.release.done_free', name:)
      end
    end

    def scrub_teams!(user_pokemon_id)
      profile = @user.trainer_profile
      %i[attack_team_ids defense_team_ids].each do |column|
        ids = Array(profile.public_send(column)).map(&:to_i) - [user_pokemon_id.to_i]
        profile.public_send(:"#{column}=", ids.presence)
      end
      profile.save! if profile.changed?
    end

    def mark_seen!(pokemon_id)
      return if PokemonEncounter.exists?(user_id: @user.id, pokemon_id:)

      PokemonEncounter.create!(
        user_id: @user.id, pokemon_id:, source: 'release', status: :expired,
        expires_at: Time.current, shiny: false
      )
    end
  end
end
