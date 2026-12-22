# frozen_string_literal: true

# One glossary row for a fiction: how a source name/term is written in Ukrainian.
class FictionGlossaryEntry < ApplicationRecord
  include NormalizesWhitespace

  SOURCE_MAX = 120
  CANONICAL_MAX = 120
  NOTE_MAX = 240

  belongs_to :fiction, touch: true

  normalizes_squished :source, :canonical, :note

  before_validation :blank_note_to_nil

  validates :source, :canonical, presence: true
  validates :source, length: { maximum: SOURCE_MAX }
  validates :canonical, length: { maximum: CANONICAL_MAX }
  validates :note, length: { maximum: NOTE_MAX }, allow_nil: true
  validates :source, uniqueness: { scope: :fiction_id, case_sensitive: false }

  scope :ordered, lambda {
    order(Arel.sql('LOWER(source) ASC'), Arel.sql('LOWER(canonical) ASC'), :id)
  }
  scope :matching, lambda { |query|
    q = query.to_s.squish
    if q.blank?
      all
    else
      pattern = "%#{sanitize_sql_like(q)}%"
      where('source LIKE :q OR canonical LIKE :q OR IFNULL(note, "") LIKE :q', q: pattern)
    end
  }

  private

  def blank_note_to_nil
    self.note = note.presence
  end
end
