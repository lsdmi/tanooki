# frozen_string_literal: true

# Extra raid bosses beside the five legendaries. Each form is its own raid-only row, so a catchable
# Charizard or Pikachu stays in the dex. Sprites come from the Project Pokémon Gen 1 3D index.
class AddRaidBossForms < ActiveRecord::Migration[8.1]
  SPRITES = Rails.root.join('db/pokemon_sprites')
  LEGEND_SLUGS = %w[artikuno zapdos moltres miutu miu].freeze

  FORMS = [
    { dex_id: 3, name: 'Мегавінузавр', slug: 'mega-venusaur', sprite: 'venusaur-mega.gif',
      types: %w[grass poison], base_hp: 80, base_attack: 122 },
    { dex_id: 6, name: 'Мегачаризард X', slug: 'mega-charizard-x', sprite: 'charizard-megax.gif',
      types: %w[fire dragon], base_hp: 78, base_attack: 130 },
    { dex_id: 6, name: 'Мегачаризард Y', slug: 'mega-charizard-y', sprite: 'charizard-megay.gif',
      types: %w[fire flying], base_hp: 78, base_attack: 159 },
    { dex_id: 9, name: 'Мегабластойз', slug: 'mega-blastoise', sprite: 'blastoise-mega.gif',
      types: %w[water], base_hp: 79, base_attack: 135 },
    { dex_id: 15, name: 'Мегабідріл', slug: 'mega-beedrill', sprite: 'beedrill-mega.gif',
      types: %w[bug poison], base_hp: 65, base_attack: 150 },
    { dex_id: 65, name: 'Мегаалаказам', slug: 'mega-alakazam', sprite: 'alakazam-mega.gif',
      types: %w[psychic], base_hp: 55, base_attack: 175 },
    { dex_id: 80, name: 'Мегаслоубро', slug: 'mega-slowbro', sprite: 'slowbro-mega.gif',
      types: %w[water psychic], base_hp: 95, base_attack: 130 },
    { dex_id: 94, name: 'Мегаґенґар', slug: 'mega-gengar', sprite: 'gengar-mega.gif',
      types: %w[ghost poison], base_hp: 60, base_attack: 170 },
    { dex_id: 115, name: 'Мегакенґасхан', slug: 'mega-kangaskhan', sprite: 'kangaskhan-mega.gif',
      types: %w[normal], base_hp: 105, base_attack: 125 },
    { dex_id: 127, name: 'Мегапінсир', slug: 'mega-pinsir', sprite: 'pinsir-mega.gif',
      types: %w[bug flying], base_hp: 65, base_attack: 155 },
    { dex_id: 130, name: 'Мегаґярадос', slug: 'mega-gyarados', sprite: 'gyarados-mega.gif',
      types: %w[water], base_hp: 95, base_attack: 155 },
    { dex_id: 142, name: 'Мегааеродактиль', slug: 'mega-aerodactyl', sprite: 'aerodactyl-mega.gif',
      types: %w[rock flying], base_hp: 80, base_attack: 135 },
    { dex_id: 150, name: "Мегам'юту X", slug: 'mega-mewtwo-x', sprite: 'mewtwo-megax.gif',
      types: %w[psychic fighting], base_hp: 106, base_attack: 190 },
    { dex_id: 150, name: "Мегам'юту Y", slug: 'mega-mewtwo-y', sprite: 'mewtwo-megay.gif',
      types: %w[psychic], base_hp: 106, base_attack: 194 },
    { dex_id: 25, name: 'Пікачу Еша', slug: 'pikachu-ash', sprite: 'pikachu-kantocap.gif',
      types: %w[electric], base_hp: 35, base_attack: 55 },
    { dex_id: 25, name: 'Пікачу рок-зірка', slug: 'pikachu-rockstar', sprite: 'pikachu-rockstar-shiny.gif',
      types: %w[electric], base_hp: 35, base_attack: 55 },
    { dex_id: 25, name: 'Пікачу Лібре', slug: 'pikachu-libre', sprite: 'pikachu-libre-shiny.gif',
      types: %w[electric], base_hp: 35, base_attack: 55 }
  ].freeze

  class Species < ActiveRecord::Base
    self.table_name = 'pokemons'
  end

  class TypeRelation < ActiveRecord::Base
    self.table_name = 'pokemon_type_relations'
  end

  def up
    # MySQL keeps the column if a later step fails, so a retry has to reuse it.
    add_column :pokemons, :raid_only, :boolean, null: false, default: false, if_not_exists: true
    add_index :pokemons, :raid_only, if_not_exists: true
    # Earlier migrations cache pokemons columns; the inner model still misses the new attribute.
    Species.reset_column_information
    Species.where(slug: LEGEND_SLUGS).update_all(raid_only: true)
    seed_forms
  end

  def down
    ids = Species.where(slug: FORMS.pluck(:slug)).ids
    TypeRelation.where(pokemon_id: ids).delete_all
    ActiveStorage::Attachment.where(record_type: 'Pokemon', record_id: ids).find_each(&:purge)
    Species.where(id: ids).delete_all
    remove_index :pokemons, :raid_only
    remove_column :pokemons, :raid_only
  end

  private

  def seed_forms
    type_ids = select_rows('SELECT `key`, id FROM pokemon_types').to_h
    FORMS.each do |attributes|
      next if Species.exists?(slug: attributes[:slug])

      species = create_species(attributes)
      attributes[:types].each { |key| TypeRelation.create!(pokemon_id: species.id, pokemon_type_id: type_ids.fetch(key)) }
      attach_sprite(species, attributes[:sprite])
    end
  end

  def create_species(attributes)
    # Production keeps a self-FK on line_root_id, so the placeholder has to be a real row.
    species = Species.create!(**attributes.slice(:dex_id, :name, :slug, :base_hp, :base_attack),
                              rarity: 5, wild: false, raid_only: true, line_root_id: Species.minimum(:id))
    species.update!(line_root_id: species.id)
    species
  end

  def attach_sprite(species, filename)
    path = SPRITES.join(filename)
    blob = ActiveStorage::Blob.create_and_upload!(io: path.open, filename:, content_type: content_type_for(path))
    blob.analyze
    ActiveStorage::Attachment.create!(name: 'sprite', record_type: 'Pokemon', record_id: species.id, blob:)
  end

  def content_type_for(path)
    path.binread(8).start_with?("\x89PNG".b) ? 'image/png' : 'image/gif'
  end
end
