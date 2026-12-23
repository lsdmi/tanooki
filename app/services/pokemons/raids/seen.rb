# frozen_string_literal: true

module Pokemons
  module Raids
    # The first strike on a weekly boss is enough to meet that exact form.
    class Seen
      def self.mark!(user, pokemon)
        return if PokemonEncounter.exists?(user:, pokemon:)

        PokemonEncounter.create!(user:, pokemon:, source: 'raid', status: :expired,
                                 expires_at: Time.current, shiny: false)
      end
    end
  end
end
