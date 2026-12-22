# frozen_string_literal: true

module Pokemons
  # Monday: settle last week's raid and open the next boss.
  class RaidWeekJob < ApplicationJob
    queue_as :default

    def perform
      Raids::EnsureCurrent.call
    end
  end
end
