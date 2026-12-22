# frozen_string_literal: true

module Pokemons
  module Raids
    # Telegram lines for the weekly digest: this week's boss, and last week's result when it has settled.
    class DigestCopy
      def self.call
        new.call
      end

      def call
        [current_line, previous_line].compact.join("\n")
      end

      private

      def current_line
        raid = EnsureCurrent.call
        return unless raid

        name = ERB::Util.html_escape(raid.pokemon.name)
        if raid.open?
          "⚔️ <b>рейд тижня</b> — #{name}. Разом бийте боса в студії."
        else
          result_line(raid)
        end
      end

      def previous_line
        starts_at, = EnsureCurrent.window
        raid = PokemonRaid.includes(:pokemon).find_by(starts_at: starts_at - 7.days)
        return unless raid&.settled_at?

        current = PokemonRaid.current.first
        return if current && raid.id == current.id

        result_line(raid)
      end

      def result_line(raid)
        name = ERB::Util.html_escape(raid.pokemon.name)
        if raid.won?
          "⚔️ <b>рейд</b> — #{name} переможено."
        else
          "⚔️ <b>рейд</b> — #{name} утік."
        end
      end
    end
  end
end
