# frozen_string_literal: true

# Placeholder + DB-backed content for `fictions/genres#show`.
class FictionGenrePageSkeleton
  include Rails.application.routes.url_helpers
  include FictionGenrePageNewReleases

  def initialize(genre, filter: ContentFilters::Preference.open)
    @genre = genre
    @filter = filter
  end

  attr_reader :genre, :filter

  def breadcrumbs
    [
      { label: 'Головна', path: '/' },
      { label: 'Ранобе', path: fictions_path },
      { label: @genre.name, path: nil }
    ]
  end

  def new_releases_featured
    new_releases_ranked_cards.first(2)
  end

  def new_releases_thumbs
    new_releases_ranked_cards.drop(2).first(6)
  end

  def popular_top_eight_fiction_ids
    @popular_top_eight_fiction_ids ||= Fictions::Ranker.most_read_fiction_ids_for_genre(@genre, limit: 8)
  end

  private

  def helpers
    @helpers ||= ApplicationController.helpers
  end
end
