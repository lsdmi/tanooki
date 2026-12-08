# frozen_string_literal: true

# A closed year's awards, frozen as the plain hash from AnnualAwards::Payload. One row per year.
class AnnualAwardSnapshot < ApplicationRecord
  validates :year, presence: true, uniqueness: true
  validates :payload, presence: true
end
