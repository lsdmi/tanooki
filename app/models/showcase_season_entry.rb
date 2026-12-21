# frozen_string_literal: true

# One fiction slot in a showcase season. A kit is ready only with both banner and lettering.
class ShowcaseSeasonEntry < ApplicationRecord
  belongs_to :showcase_season, inverse_of: :entries
  belongs_to :fiction

  validates :position, inclusion: { in: 1..ShowcaseSeason::SLOT_COUNT }
  validates :position, uniqueness: { scope: :showcase_season_id }
  validates :fiction_id, uniqueness: { scope: :showcase_season_id }

  def ready?
    fiction.showcase_kit_ready?
  end
end
