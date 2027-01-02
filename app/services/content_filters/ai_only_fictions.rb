# frozen_string_literal: true

module ContentFilters
  # Works whose every team pair is assisted. Originals never count as AI-only.
  class AiOnlyFictions
    def self.relation
      Fiction.where(id: paired_ids).where.not(id: kept_ids).where.not(id: original_ids)
    end

    def self.ids
      relation.pluck(:id)
    end

    def self.paired_ids
      FictionScanlator.select(:fiction_id)
    end
    private_class_method :paired_ids

    def self.kept_ids
      FictionScanlator.where(ai_assist: [nil, 'none']).select(:fiction_id)
    end
    private_class_method :kept_ids

    def self.original_ids
      FictionGenre.where(genre_id: Genre.where(slug: Genre::ORIGINAL_SLUG).select(:id)).select(:fiction_id)
    end
    private_class_method :original_ids
  end
end
