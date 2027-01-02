# frozen_string_literal: true

module AiTranslationMarkers
  # Fiction-page TOC: hide chapters whose every team is assisted. The reader drawer stays whole.
  class TocVisibility
    def initialize(fiction, hide:)
      @fiction = fiction
      @hide = hide == true
    end

    def active?
      @hide && Marks.any_marked?(@fiction.id)
    end

    def listed(chapters)
      return chapters unless active?

      preload(chapters)
      chapters.select { |chapter| visible_chapter?(chapter) }
    end

    def hidden_team?(scanlator_id)
      active? && Marks.marked?(@fiction.id, scanlator_id)
    end

    def apply(scope)
      return scope unless active?

      scope.where.not(id: hidden_chapter_ids)
    end

    private

    def visible_chapter?(chapter)
      teams = chapter.scanlators
      return true if teams.empty?

      teams.any? { |team| !Marks.marked?(@fiction.id, team.id) }
    end

    def preload(chapters)
      ActiveRecord::Associations::Preloader.new(records: chapters, associations: :scanlators).call
    end

    def hidden_chapter_ids
      assisted = Marks.assisted_ids(@fiction.id).to_a
      chapter_ids = @fiction.chapters.select(:id)
      teamed = ChapterScanlator.where(chapter_id: chapter_ids).select(:chapter_id)
      kept = ChapterScanlator.where(chapter_id: chapter_ids).where.not(scanlator_id: assisted).select(:chapter_id)
      Chapter.where(id: teamed).where.not(id: kept).select(:id)
    end
  end
end
