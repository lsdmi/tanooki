# frozen_string_literal: true

module Pokemons
  # Game timings in one place.
  module Balance
    CATCH_COOLDOWN = 4.hours
    TRAINING_COOLDOWN = 4.hours
    # Experience from a training that does not level up.
    TRAINING_EXPERIENCE = 1
    EXPERIENCE_CAP = 100
    # Also the opponent reroll window: one reroll per battle cooldown.
    BATTLE_COOLDOWN = 4.hours
    # Minimum gap between wild pop-ups. Longer than the catch cooldown so ignored pop-ups stay rare.
    ENCOUNTER_DELAY = 8.hours
    # A pair that fought this recently (either side attacking) plays unranked.
    RANKED_REMATCH_GAP = 24.hours
    # Profile challenges ignore the 4 h battle rest. The minute rate limit stops bursts; this cap stops an
    # experience farm, because a friendly fight still grants battle experience.
    FRIENDLY_CHALLENGE_DAILY_CAP = 10
    # A second POST for the same pair inside this window is a double tap, not a new challenge.
    FRIENDLY_CHALLENGE_DEBOUNCE = 5.seconds
    # Opponents are trainers who attacked, caught or trained this recently. Being attacked does not count: a trainer
    # who left would otherwise stay "active" from the battles they are offered for. Seasons are a separate clock
    # (two calendar months); this window only gates who Matchmaker offers.
    ACTIVE_WINDOW = 30.days
    # The opponent is drawn from this many active trainers with the nearest Glicko-2 ratings.
    NEAREST_OPPONENTS = 5
    # Recent defenders the attacker is not offered again while anyone else is available.
    RECENT_OPPONENTS = 3
    # Ordered attack / defense roster size (Phase 5.1). Engine v2 caps the field at the same number.
    TEAM_SIZE = 6
    # Wild shiny roll: one in SHINY_ODDS encounters. Stored on the encounter and copied to user_pokemons.
    SHINY_ODDS = 256
    # Shiny combatants fight a little harder: both HP and attack use this multiplier in engine v2.
    SHINY_STAT_BONUS = 1.1
    # Ranked win candy (unranked rematches earn nothing). Cap is the max ledger total for reason ranked_win per day.
    RANKED_WIN_CANDIES = 2
    RANKED_WIN_CANDY_DAILY_CAP = 10
    # Release: once per line per season. payout = RELEASE_BASE + rarity_rank × level, capped.
    # Catch-and-release is not a farm: the season lock blocks a second payout for that line.
    RELEASE_BASE = 5
    RELEASE_CANDY_CAP = 50
    # Engine HP is base^0.2, so the stored snapshot base_hp is raised until combat HP is this many times official.
    RAID_BOSS_HP_FACTOR = 8
    RAID_BOSS_EXPERIENCE = 100
    # Shared bar: last week's raiders times this, scaled by the boss combat HP against Zapdos.
    RAID_HP_PER_ACTIVE = 4_000
    RAID_REFERENCE_BASE_HP = 90
    # One free attack a day, plus one per newly completed chapter, capped.
    RAID_EXTRA_ATTACK_DAILY_CAP = 3
    RAID_ATTACK_CANDIES = 1
    # A beaten boss stays out of the pool for a year. An escaped boss can return sooner.
    RAID_BOSS_LOCK = 52.weeks
  end
end
