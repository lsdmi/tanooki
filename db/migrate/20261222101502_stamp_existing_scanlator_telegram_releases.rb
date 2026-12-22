# frozen_string_literal: true

# Teams already have telegram_id. Stamp live chapters so the detector does not dump the back catalogue.
class StampExistingScanlatorTelegramReleases < ActiveRecord::Migration[8.1]
  def up
    Scanlator.where.not(telegram_id: [nil, '']).find_each do |scanlator|
      Scanlators::StampExistingReleases.call(scanlator)
    end
  end

  def down
    # Idempotency stamps stay; rolling back would re-open a history dump.
  end
end
