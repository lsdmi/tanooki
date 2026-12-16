# frozen_string_literal: true

# Drops sold trainer-card cosmetics from bags and item_effects (catalog keys removed).
class RemovePokemonCosmetics < ActiveRecord::Migration[8.1]
  COSMETIC_KEYS = %w[arena_ticket profile_frame card_background].freeze
  SCRUB_EFFECTS_SQL = <<~SQL.squish
    UPDATE trainer_profiles
    SET item_effects = JSON_REMOVE(
      item_effects,
      '$.card_style',
      '$.profile_frame',
      '$.card_background'
    )
    WHERE JSON_CONTAINS_PATH(
      item_effects, 'one',
      '$.card_style', '$.profile_frame', '$.card_background'
    )
  SQL

  def up
    delete_cosmetic_items
    scrub_cosmetic_effects
  end

  def down
    # Cosmetic catalog keys are gone; bag stock cannot be restored.
  end

  private

  def delete_cosmetic_items
    say_with_time 'delete cosmetic trainer_items' do
      quoted = COSMETIC_KEYS.map { |key| connection.quote(key) }.join(', ')
      execute "DELETE FROM trainer_items WHERE item_key IN (#{quoted})"
    end
  end

  def scrub_cosmetic_effects
    say_with_time('scrub cosmetic item_effects keys') { execute SCRUB_EFFECTS_SQL }
  end
end
