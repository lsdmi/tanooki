# frozen_string_literal: true

# Raid bosses were first seeded with Black/White pixel GIFs. The rest of the dex uses the
# Project Pokémon 3D model sprites (normal-sprite), so replace the five attachments.
class ReattachRaidBossSprites < ActiveRecord::Migration[8.1]
  SPRITES = Rails.root.join('db/pokemon_sprites')
  FILES = {
    144 => 'articuno.gif',
    145 => 'zapdos.gif',
    146 => 'moltres.gif',
    150 => 'mewtwo.gif',
    151 => 'mew.gif'
  }.freeze

  def up
    FILES.each { |dex_id, filename| reattach(dex_id, filename) }
  end

  def down
    raise ActiveRecord::IrreversibleMigration
  end

  private

  def reattach(dex_id, filename)
    id = select_value("SELECT id FROM pokemons WHERE dex_id = #{Integer(dex_id)}")
    return unless id

    ActiveStorage::Attachment.where(record_type: 'Pokemon', record_id: id, name: 'sprite').find_each(&:purge)
    blob = ActiveStorage::Blob.create_and_upload!(io: SPRITES.join(filename).open, filename:,
                                                  content_type: 'image/gif')
    blob.analyze
    ActiveStorage::Attachment.create!(name: 'sprite', record_type: 'Pokemon', record_id: id, blob:)
  end
end
