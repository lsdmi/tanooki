# frozen_string_literal: true

module Pokemons
  module Raids
    # One free attack per Kyiv day, plus one per chapter finished that day, capped.
    class Allowance
      def self.remaining(user, at: Time.zone.now)
        new(user, at:).remaining
      end

      def initialize(user, at: Time.zone.now)
        @user = user
        @day = at.in_time_zone.all_day
      end

      def remaining
        [allowed - used, 0].max
      end

      def allowed
        1 + [chapters, Balance::RAID_EXTRA_ATTACK_DAILY_CAP].min
      end

      private

      def used
        PokemonRaidAttack.where(user_id: @user.id, created_at: @day).count
      end

      def chapters
        ReadingChapterRead.where(user_id: @user.id, completed_at: @day).count
      end
    end
  end
end
