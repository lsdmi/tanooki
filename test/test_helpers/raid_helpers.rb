# frozen_string_literal: true

module RaidHelpers
  LEGEND_SLUGS = { 144 => 'artikuno', 145 => 'zapdos', 146 => 'moltres', 150 => 'miutu', 151 => 'miu' }.freeze

  # Species for the raid pool. Fixtures replace the migrated bosses, so tests seed their own.
  def create_raid_boss(dex_id: 145)
    slug = LEGEND_SLUGS.fetch(dex_id, "raid-#{dex_id}")
    pokemon = Pokemon.find_by(slug:) || Pokemon.find_by(dex_id:, raid_only: true) || build_raid_boss(dex_id, slug)
    pokemon.update!(slug:) if pokemon.slug != slug
    attach_raid_sprite(pokemon)
  end

  def build_raid_boss(dex_id, slug)
    pokemon = Pokemon.new(
      dex_id:, name: "Raid #{dex_id}", slug:, rarity: 5, wild: false, raid_only: true,
      base_hp: 90, base_attack: 95, line_root: pokemons(:one)
    )
    pokemon.sprite.attach(io: file_fixture('cover_valid.webp').open, filename: "#{slug}.webp")
    pokemon.save!
    pokemon.update!(line_root_id: pokemon.id)
    pokemon
  end
  private :build_raid_boss

  def attach_raid_sprite(pokemon)
    pokemon.update!(raid_only: true, wild: false) unless pokemon.raid_only?
    return pokemon if pokemon.sprite.attached?

    pokemon.sprite.attach(io: file_fixture('cover_valid.webp').open, filename: "#{pokemon.slug}.webp")
    pokemon
  end
  private :attach_raid_sprite
end
