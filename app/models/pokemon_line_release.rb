# frozen_string_literal: true

# One candy-paying release of a species line per trainer per season (anti-farming for 5.8).
class PokemonLineRelease < ApplicationRecord
  belongs_to :user
  belongs_to :line_root, class_name: 'Pokemon'
  belongs_to :pokemon_season

  validates :candies, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
end
