# frozen_string_literal: true

module Pokemons
  # Dex leaderboard rank labels, battle result badges and training/battle cooldown copy for the dex UI.
  module DexHelper
    RESULT_BADGE = 'inline-flex items-center gap-1 px-2 py-0.5 text-xs/4 font-medium ring-1 ring-inset'
    RESULT_WON = 'bg-status-success-subtle-bg text-status-success-subtle-fg ring-status-success-subtle-border'
    RESULT_LOST = 'bg-status-danger-subtle-bg text-status-danger-subtle-fg ring-status-danger-subtle-border'
    # The lowest percentile of each title in pokemons.titles: bands narrow towards the top, «Чемпіон» is the top 1%.
    TITLE_PERCENTILES = [0, 0.15, 0.30, 0.45, 0.58, 0.70, 0.80, 0.87, 0.92, 0.955, 0.975, 0.99].freeze

    def training_cooldown?(user)
      user.trainer_profile.training_on_cooldown?
    end

    def training_cooldown_reason(user)
      cooldown_message_for(user.trainer_profile.last_training_at, Balance::TRAINING_COOLDOWN)
    end

    def reason_for_cooldown(current_user)
      cooldown_message_for(current_user.trainer_profile.last_battle_at || 1.year.ago, Balance::BATTLE_COOLDOWN)
    end

    def trainer_caption(user, dex_leaderboard)
      "#{dex_title(dex_leaderboard.percentile_for(user))} ##{dex_leaderboard.rank_for(user)}"
    end

    # «Перемога» / «Поразка» with a trophy or a crossed shield, so the result does not rest on colour alone.
    def battle_result_badge(won)
      tag.span(class: "#{RESULT_BADGE} #{won ? RESULT_WON : RESULT_LOST}") do
        safe_join([battle_result_icon(won), won ? 'Перемога' : 'Поразка'])
      end
    end

    # +percentile+ from DexLeaderboard#percentile_for; nil (no battles yet) gets the first title.
    def dex_title(percentile)
      t('pokemons.titles')[TITLE_PERCENTILES.rindex { |from| from <= percentile.to_f }]
    end

    def scout_icon(size = 'size-3.5')
      render Pokemons::IconComponent.new(:binoculars, size:)
    end

    def battle_share_icon(size = 'size-3.5')
      render Pokemons::IconComponent.new(:external_link, size:)
    end

    # One quiet line after a fight: «Перемога над Ім’я» / «Поразка від Ім’я».
    def hud_battle_confirmation(user, battle)
      return if battle.blank?

      opponent = battle.attacker == user ? battle.defender : battle.attacker
      key = battle.winner == user ? 'pokemons.battle.hud_won' : 'pokemons.battle.hud_lost'
      t(key, name: opponent.name)
    end

    # One quiet line: «Поки вас не було · 2 перемоги · 1 поразка».
    def defense_away_sentence(report)
      parts = []
      parts << t('pokemons.away.wins', count: report.wins) if report.wins.positive?
      parts << t('pokemons.away.losses', count: report.losses) if report.losses.positive?
      [t('pokemons.away.headline'), *parts].join(' · ')
    end

    def daily_quest_label(quest)
      t("pokemons.daily_quests.#{quest.quest_key}", count: quest.target)
    end

    def daily_quest_progress_label(quest)
      return t('pokemons.daily_quests.done') if quest.completed?

      "#{quest.progress}/#{quest.target}"
    end

    def weekly_streak_progress_label(streak)
      return t('pokemons.daily_quests.done') if streak.claimed?

      "#{streak.days}/#{streak.required}"
    end

    # «Коло морозу · 26» — the same circle name the closed-season badge uses.
    def season_label(season)
      circle = SeasonBadgeHelper::CIRCLES.fetch(season.starts_on.month)
      t('pokemons.seasons.label',
        circle: t("pokemons.seasons.names.#{circle}"),
        year: season.starts_on.strftime('%y'))
    end

    private

    def battle_result_icon(won)
      render Pokemons::IconComponent.new(won ? :trophy : :shield_x)
    end

    def cooldown_message_for(time, cooldown)
      remaining_minutes = ((cooldown.to_i - (Time.current - time)) / 1.minute).floor
      remaining_minutes = cooldown.in_minutes.to_i if remaining_minutes.negative?

      "#{remaining_minutes} хв"
    end
  end
end
