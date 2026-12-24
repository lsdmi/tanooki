# frozen_string_literal: true

require 'test_helper'

module Pokemons
  class DexHelperTest < ActionView::TestCase
    include DexHelper

    test 'battle_result_badge names the outcome in its status colour' do
      render html: battle_result_badge(true) + battle_result_badge(false)

      assert_select 'span.bg-status-success-subtle-bg', text: 'Перемога'
      assert_select 'span.bg-status-danger-subtle-bg', text: 'Поразка'
      assert_select 'svg[aria-hidden=true]', count: 2
    end

    test 'scout_icon renders decorative binoculars' do
      render html: scout_icon

      assert_select 'svg[aria-hidden=true].size-3\\.5'
      assert_select 'svg path', count: IconComponent::PATHS.fetch(:binoculars).size
    end

    test 'battle_share_icon renders a decorative external link' do
      render html: battle_share_icon

      assert_select 'svg[aria-hidden=true].size-3\\.5'
      assert_select 'svg path', count: IconComponent::PATHS.fetch(:external_link).size
    end

    test 'hud_battle_confirmation names a win and a loss' do
      user = users(:user_one)
      other = users(:user_two)
      won = PokemonBattle.new(attacker: user, defender: other, winner: user)
      lost = PokemonBattle.new(attacker: other, defender: user, winner: other)

      assert_equal "Перемога над #{other.name}", hud_battle_confirmation(user, won)
      assert_equal "Поразка від #{other.name}", hud_battle_confirmation(user, lost)
      assert_nil hud_battle_confirmation(user, nil)
    end

    test 'defense_away_sentence joins only the non-zero sides' do
      line = defense_away_sentence(DefenseAway::Report.new(2, 1))

      assert_equal 'Поки вас не було · 2 перемоги · 1 поразка', line
      assert_equal 'Поки вас не було · 1 перемога',
                   defense_away_sentence(DefenseAway::Report.new(1, 0))
    end

    test 'daily quest labels use Ukrainian copy' do
      open = TrainerDailyQuest.new(quest_key: 'read_fantasy_chapters', progress: 1, target: 2)
      done = TrainerDailyQuest.new(quest_key: 'win_battle', progress: 1, target: 1,
                                   completed_at: Time.current)

      assert_equal 'Прочитайте 2 розділи фентезі', daily_quest_label(open)
      assert_equal 'Виграйте бій', daily_quest_label(done)
    end

    test 'daily quest progress uses Ukrainian copy' do
      open = TrainerDailyQuest.new(quest_key: 'read_fantasy_chapters', progress: 1, target: 2)
      done = TrainerDailyQuest.new(quest_key: 'win_battle', progress: 1, target: 1,
                                   completed_at: Time.current)

      assert_equal '1/2', daily_quest_progress_label(open)
      assert_equal 'виконано', daily_quest_progress_label(done)
    end

    test 'weekly streak progress uses Ukrainian copy' do
      open = Pokemons::DailyQuests::WeeklyStreak::Status.new(
        days: 3, required: 5, claimed: false, week_start: Date.new(2026, 10, 19)
      )
      done = Pokemons::DailyQuests::WeeklyStreak::Status.new(
        days: 5, required: 5, claimed: true, week_start: Date.new(2026, 10, 19)
      )

      assert_equal '3/5', weekly_streak_progress_label(open)
      assert_equal 'виконано', weekly_streak_progress_label(done)
    end

    test 'season_label names the open circle the same way the badge does' do
      season = PokemonSeason.new(starts_on: Date.new(2026, 11, 1), ends_on: Date.new(2026, 12, 31))

      assert_equal 'Коло морозу · 26', season_label(season)
    end

    test 'dex_title gives a trainer without battles the first title' do
      assert_equal 'Новачок', dex_title(nil)
    end

    test 'dex_title maps a percentile to its band' do
      assert_equal(['Новачок', 'Юнак', 'Власник значка', 'Лідер стадіону', 'Майстер покемонів', 'Чемпіон'],
                   [0.0, 0.15, 0.6, 0.9, 0.96, 0.99].map { |percentile| dex_title(percentile) })
      assert_equal 'Елітна четвірка', dex_title(0.989)
    end

    test 'every title band has a label' do
      assert_equal TITLE_PERCENTILES.size, t('pokemons.titles').size
    end
  end
end
