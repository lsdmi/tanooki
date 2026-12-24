# frozen_string_literal: true

module Pokemons
  # Compact duel: you, the text «Бій» control, and the pinned opponent.
  class OpponentCardComponent < ViewComponent::Base
    def initialize(opponent:, dex_leaderboard:)
      super()
      @opponent = opponent
      @dex_leaderboard = dex_leaderboard
    end

    private

    attr_reader :opponent, :dex_leaderboard
  end
end
