# frozen_string_literal: true

module Search
  # In-process 5-minute snapshot of the small lookup tables used by the navbar search overlay
  # (authors, scanlators, active tags, genres, tales). Avoids 5 sequential LIKE queries per keystroke.
  class OverlayDirectory
    TTL = 5.minutes
    STORE = ActiveSupport::Cache::MemoryStore.new(size: 2.megabytes)

    ScanlatorEntry = Data.define(:id, :title, :slug) do
      def to_param = slug.presence || id.to_s
    end
    TagEntry = Data.define(:slug, :name, :explicit)
    GenreEntry = Data.define(:id, :name)
    TaleEntry = Data.define(:id, :title, :slug) do
      def to_param = slug.presence || id.to_s
    end

    Snapshot = Data.define(:authors, :scanlators, :tags, :genres, :tales)

    class << self
      def current
        STORE.fetch('snapshot', expires_in: TTL) { load_snapshot }
      end

      def clear!
        STORE.clear
      end

      private

      def load_snapshot
        Snapshot.new(
          authors: load_authors,
          scanlators: load_scanlators,
          tags: load_tags,
          genres: load_genres,
          tales: load_tales
        )
      end

      def load_authors
        Fiction.where.not(author: [nil, '']).distinct.order(:author).pluck(:author)
      end

      def load_scanlators
        Scanlator.order(:title).pluck(:id, :title, :slug).map do |id, title, slug|
          ScanlatorEntry.new(id:, title:, slug:)
        end
      end

      def load_tags
        FictionTag.active.order(:name).pluck(:slug, :name, :explicit).map do |slug, name, explicit|
          TagEntry.new(slug:, name:, explicit: explicit == true)
        end
      end

      def load_genres
        Genre.order(:name).pluck(:id, :name).map do |id, name|
          GenreEntry.new(id:, name:)
        end
      end

      def load_tales
        Publication.order(created_at: :desc).pluck(:id, :title, :slug).map do |id, title, slug|
          TaleEntry.new(id:, title:, slug:)
        end
      end
    end
  end
end
