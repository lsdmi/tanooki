# frozen_string_literal: true

# Weekly legendary raids. The five Gen 1 legendaries are never caught: they are the bosses.
# Sprites are the Project Pokémon 3D model GIFs in db/pokemon_sprites, same set as the rest of the dex.
# Stats are the official ones.
class CreatePokemonRaids < ActiveRecord::Migration[8.1]
  SPRITES = Rails.root.join('db/pokemon_sprites')

  SPECIES = [
    { dex_id: 144, name: 'Артікуно', slug: 'artikuno', sprite: 'articuno.gif', types: %w[ice flying],
      base_hp: 90, base_attack: 95 },
    { dex_id: 145, name: 'Запдос', slug: 'zapdos', sprite: 'zapdos.gif', types: %w[electric flying],
      base_hp: 90, base_attack: 125 },
    { dex_id: 146, name: 'Молтрес', slug: 'moltres', sprite: 'moltres.gif', types: %w[fire flying],
      base_hp: 90, base_attack: 125 },
    { dex_id: 150, name: "М'юту", slug: 'miutu', sprite: 'mewtwo.gif', types: %w[psychic],
      base_hp: 106, base_attack: 154 },
    { dex_id: 151, name: "М'ю", slug: 'miu', sprite: 'mew.gif', types: %w[psychic],
      base_hp: 100, base_attack: 100 }
  ].freeze

  class Species < ActiveRecord::Base
    self.table_name = 'pokemons'
  end

  class TypeRelation < ActiveRecord::Base
    self.table_name = 'pokemon_type_relations'
  end

  def up
    create_raid_tables
    seed_species
  end

  def down
    drop_table :pokemon_raid_badges
    drop_table :raid_attacks
    drop_table :pokemon_raids
    ids = Species.where(dex_id: SPECIES.pluck(:dex_id)).ids
    TypeRelation.where(pokemon_id: ids).delete_all
    ActiveStorage::Attachment.where(record_type: 'Pokemon', record_id: ids).find_each(&:purge)
    Species.where(id: ids).delete_all
  end

  private

  def create_raid_tables
    create_table :pokemon_raids, if_not_exists: true do |t|
      t.references :pokemon, null: false, foreign_key: true
      t.datetime :starts_at, null: false
      t.datetime :ends_at, null: false
      t.integer :hp_total, null: false
      t.integer :damage_dealt, null: false, default: 0
      t.datetime :settled_at
      t.boolean :won, null: false, default: false
      t.timestamps
      t.index :starts_at, unique: true
    end

    create_table :raid_attacks, if_not_exists: true do |t|
      t.references :pokemon_raid, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.integer :damage, null: false
      t.bigint :seed, null: false
      t.json :attacker_team, null: false
      t.json :defender_team, null: false
      t.json :events, null: false
      t.datetime :created_at, null: false
      t.index %i[pokemon_raid_id user_id created_at], name: 'index_raid_attacks_on_raid_user_created'
      t.index %i[user_id created_at], name: 'index_raid_attacks_on_user_and_created'
    end

    create_table :pokemon_raid_badges, if_not_exists: true do |t|
      t.references :user, null: false, foreign_key: true
      t.references :pokemon, null: false, foreign_key: true
      t.references :pokemon_raid, null: false, foreign_key: true
      t.datetime :created_at, null: false
      t.index %i[user_id pokemon_id], unique: true, name: 'index_pokemon_raid_badges_on_user_and_pokemon'
    end
  end

  def seed_species
    type_ids = select_rows('SELECT `key`, id FROM pokemon_types').to_h
    SPECIES.each do |attributes|
      next if Species.exists?(slug: attributes[:slug])

      species = create_species(attributes)
      attributes[:types].each { |key| TypeRelation.create!(pokemon_id: species.id, pokemon_type_id: type_ids.fetch(key)) }
      attach_sprite(species, attributes[:sprite])
    end
  end

  def create_species(attributes)
    # Production keeps a self-FK on line_root_id, so the placeholder has to be a real row.
    species = Species.create!(**attributes.slice(:dex_id, :name, :slug, :base_hp, :base_attack),
                              rarity: 5, wild: false, line_root_id: Species.minimum(:id))
    species.update!(line_root_id: species.id)
    species
  end

  def attach_sprite(species, filename)
    blob = ActiveStorage::Blob.create_and_upload!(io: SPRITES.join(filename).open, filename:,
                                                  content_type: 'image/gif')
    blob.analyze
    ActiveStorage::Attachment.create!(name: 'sprite', record_type: 'Pokemon', record_id: species.id, blob:)
  end
end
