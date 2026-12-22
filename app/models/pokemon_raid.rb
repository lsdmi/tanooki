# frozen_string_literal: true

# One weekly legendary boss. HP does not heal: damage_dealt only grows until the bar empties or the week ends.
class PokemonRaid < ApplicationRecord
  belongs_to :pokemon
  has_many :raid_attacks, class_name: 'PokemonRaidAttack', dependent: :destroy
  has_many :pokemon_raid_badges, dependent: :destroy

  validates :starts_at, :ends_at, :hp_total, presence: true
  validates :hp_total, numericality: { greater_than: 0 }

  scope :current, -> { where(starts_at: ..Time.current, ends_at: Time.current..) }

  def remaining_hp
    [hp_total - damage_dealt, 0].max
  end

  def open?
    settled_at.nil? && ends_at.future? && remaining_hp.positive?
  end

  def cache_key_damage
    "pokemons/raid/#{id}/damage"
  end
end
