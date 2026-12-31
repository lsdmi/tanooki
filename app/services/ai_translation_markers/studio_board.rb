# frozen_string_literal: true

module AiTranslationMarkers
  # Pairs a Studio user may see: own teams, or every team when the user is an admin.
  class StudioBoard
    Row = Data.define(:fiction, :pair, :scanlator, :reminder)

    def initialize(user:, fictions:)
      @user = user
      @fictions = Array(fictions)
    end

    def rows_for(fiction)
      rows_by_fiction[fiction.id] || []
    end

    def any?
      rows_by_fiction.values.any?(&:any?)
    end

    def reminder?
      rows_by_fiction.values.flatten.any?(&:reminder)
    end

    private

    attr_reader :user, :fictions

    def rows_by_fiction
      @rows_by_fiction ||= build_rows
    end

    def build_rows
      pairs.each_with_object(Hash.new { |hash, key| hash[key] = [] }) do |pair, rows|
        next if Pair.original?(pair.fiction)

        rows[pair.fiction_id] << Row.new(
          fiction: pair.fiction,
          pair:,
          scanlator: pair.scanlator,
          reminder: pair_reminder?(pair)
        )
      end
    end

    def pairs
      scope = FictionScanlator.where(fiction_id: fictions.map(&:id)).includes(:scanlator, fiction: :genres)
      scope = scope.where(scanlator_id: user.scanlator_ids) unless user.admin?
      scope.sort_by { |pair| pair.scanlator.title.to_s }
    end

    def pair_reminder?(pair)
      pair.ai_assist.nil? && published_keys.include?([pair.fiction_id, pair.scanlator_id])
    end

    def published_keys
      @published_keys ||= Chapter.joins(:chapter_scanlators)
                                 .where(fiction_id: fictions.map(&:id), status: 'published')
                                 .distinct
                                 .pluck(:fiction_id, 'chapter_scanlators.scanlator_id')
                                 .to_set
    end
  end
end
