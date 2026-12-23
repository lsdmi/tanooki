# frozen_string_literal: true

require 'test_helper'

module Pokemons
  module Raids
    class AttackTest < ActiveSupport::TestCase
      include RaidHelpers

      setup do
        @user = users(:user_one)
        @boss = create_raid_boss
        @raid = EnsureCurrent.call
        @raid.update!(hp_total: 50_000, damage_dealt: 0)
      end

      test 'a strike adds damage to the shared bar' do
        result = Attack.call(@user)

        assert_predicate result, :ok?
        assert_operator result.attack.damage, :>, 0
        assert_equal result.attack.damage, @raid.reload.damage_dealt
      end

      test 'a strike stores the boss and the replay events' do
        attack = Attack.call(@user).attack

        assert_predicate attack.events, :any?
        assert_equal(-@boss.id, attack.defender_team.first['id'])
      end

      test 'the first strike marks that boss form as seen' do
        Attack.call(@user)

        assert PokemonEncounter.exists?(user: @user, pokemon: @boss, source: 'raid')
        assert_not PokemonRaidBadge.exists?(user: @user, pokemon: @boss)
      end

      test 'a second attack the same day is refused without a finished chapter' do
        assert_predicate Attack.call(@user), :ok?

        result = Attack.call(@user)

        assert_equal :spent, result.error
      end

      test 'a chapter finished today grants another attack' do
        Attack.call(@user)
        chapter = chapters(:one)
        ReadingChapterRead.create!(user: @user, fiction: chapter.fiction, chapter:, completed_at: Time.current,
                                   source: 'scroll')

        assert_predicate Attack.call(@user), :ok?
      end

      test 'does not stamp the arena rest or change battle experience' do
        experience = @user.user_pokemons.first.battle_experience

        Attack.call(@user)

        assert_equal experience, @user.user_pokemons.first.reload.battle_experience
        assert_nil @user.trainer_profile.reload.last_battle_at
      end

      test 'emptying the bar marks the raid won and badges the attacker' do
        @raid.update!(hp_total: 1)

        Attack.call(@user)

        assert_predicate @raid.reload, :won?
        assert PokemonRaidBadge.exists?(user: @user, pokemon: @boss)
        assert PokemonEncounter.exists?(user: @user, pokemon: @boss, source: 'raid')
      end

      test 'a won raid grants the strike prize when one trainer emptied the bar' do
        @raid.update!(hp_total: 1)

        Attack.call(@user)

        assert_equal 1, @user.trainer_items.find_by(item_key: 'x_attack')&.quantity
        assert_equal 1, @user.trainer_items.find_by(item_key: 'protein')&.quantity
        assert_equal 15, CandyTransaction.find_by(user: @user, reason: 'raid_win').amount
      end

      test 'an escaped boss pays no victory reward' do
        Attack.call(@user)
        travel_to @raid.ends_at + 1.minute do
          EnsureCurrent.call
        end

        assert_predicate @raid.reload, :settled_at?
        assert_not @raid.won?
        assert_not PokemonRaidBadge.exists?(user: @user, pokemon: @boss)
      end
    end
  end
end
