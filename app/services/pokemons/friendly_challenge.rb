# frozen_string_literal: true

module Pokemons
  # Unranked fight against the trainer whose profile the attacker opened. The defender comes from that
  # profile, never from the form. The 4 h battle rest does not apply and is not started.
  class FriendlyChallenge
    Result = Data.define(:battle, :error) do
      def ok? = error.nil?
    end

    def self.call(attacker, defender)
      new(attacker, defender).call
    end

    def self.available?(attacker, defender)
      attacker.present? && defender.present? && attacker.id != defender.id &&
        attacker.user_pokemons.exists? && defender.user_pokemons.exists?
    end

    def initialize(attacker, defender)
      @attacker = attacker
      @defender = defender
    end

    def call
      refusal = refusal_before_lock
      return Result.new(battle: nil, error: refusal) if refusal

      ApplicationRecord.transaction do
        lock_profiles
        refusal = refusal_under_lock
        return Result.new(battle: nil, error: refusal) if refusal

        Result.new(battle: fight, error: nil)
      end
    end

    private

    def refusal_before_lock
      return :self if @defender.nil? || @attacker.id == @defender.id
      return :no_party unless self.class.available?(@attacker, @defender)

      nil
    end

    def refusal_under_lock
      return :daily_cap if daily_cap_reached?
      return :busy if debounce?

      nil
    end

    def lock_profiles
      users = [@attacker, @defender]
      ActiveRecord::Associations::Preloader.new(records: users, associations: :trainer_profile).call
      users.sort_by(&:id).each { |user| user.trainer_profile.lock! }
    end

    def daily_cap_reached?
      PokemonBattle.where(attacker_id: @attacker.id, friendly: true, created_at: Time.zone.today.all_day)
                   .count >= Balance::FRIENDLY_CHALLENGE_DAILY_CAP
    end

    def debounce?
      PokemonBattle.between(@attacker, @defender).exists?(
        friendly: true, created_at: Balance::FRIENDLY_CHALLENGE_DEBOUNCE.ago..
      )
    end

    def fight
      teams = BattleTeams.new(@attacker, @defender, attacker_attack_bonus: x_attack_bonus)
      seed = PokemonBattle.new_seed
      result = Engine.simulate(attacker: teams.snapshot(:attacker), defender: teams.snapshot(:defender), seed:)
      persist_fight!(teams, seed, result)
    end

    def persist_fight!(teams, seed, result)
      teams.save_experience(result.experience)
      battle = PokemonBattle.record!(teams:, seed:, result:, rating_deltas: nil, friendly: true)
      record_quest_win(result, teams, battle)
      Analytics.record('pokemon_battle_started', ranked: false, friendly: true)
      battle
    end

    def x_attack_bonus
      profile = @attacker.trainer_profile
      return 1.0 unless profile.item_effect('x_attack')

      profile.write_item_effect!('x_attack', nil)
      1.2
    end

    def record_quest_win(result, teams, battle)
      winner = result.attacker_won? ? @attacker : @defender
      roster = result.attacker_won? ? :attacker : :defender
      side = result.attacker_won? ? :attack : :defense
      types = teams.snapshot(roster).combatants.flat_map(&:types).uniq
      DailyQuests::Progress.call(winner, event: :battle_win, types:, ranked: battle.ranked?, side:)
    end
  end
end
