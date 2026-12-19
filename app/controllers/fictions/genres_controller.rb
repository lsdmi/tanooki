# frozen_string_literal: true

module Fictions
  # Per-genre hub: showcase, new releases, and paginated “recommended” list.
  class GenresController < ApplicationController
    helper Library::ChapterCatalogHelper

    before_action :set_genre
    before_action :pokemon_appearance, only: [:show]

    def show
      @page_filter = current_content_filter.except_genre(@genre.id)
      @hidden_genre_page = current_content_filter.hidden_genre_ids.include?(@genre.id)
      @skeleton = FictionGenrePageSkeleton.new(@genre, filter: @page_filter)
      @index_presenter = FictionIndexPresenter.new(filter: @page_filter)
      assign_genre_showcase_carousel
      assign_genre_recent_releases
      render_genre_recent_releases_frame? && return
    end

    def showcase_next
      rotate_genre_showcase(:advance_genre!)
    end

    def showcase_prev
      rotate_genre_showcase(:retreat_genre!)
    end

    private

    def render_genre_recent_releases_frame?
      return false unless turbo_frame_request_id == 'genre-recent-fictions-page' && @genre_recent_fictions.any?

      render partial: 'fictions/genres/genre_recent_fictions_frame',
             locals: {
               skeleton: @skeleton,
               pagy: @pagy_genre_recent,
               fictions: @genre_recent_fictions
             }
      true
    end

    def set_genre
      @genre = Genre.resolve_from_slug_param(params[:slug])
      raise ActiveRecord::RecordNotFound unless @genre
    end

    def rotate_genre_showcase(cursor_method)
      pool = Fictions::IndexVariablesManager.showcase_for_genre(
        @genre, filter: current_content_filter.except_genre(@genre.id)
      )
      Fictions::ShowcaseCursor.public_send(cursor_method, session, @genre.id, pool.size)
      redirect_to fiction_genre_fictions_path(@genre)
    end

    # Same partial as fictions#index; the pool comes from IndexVariablesManager.showcase_for_genre.
    def assign_genre_showcase_carousel
      pool = Fictions::IndexVariablesManager.showcase_for_genre(@genre, filter: @page_filter).to_a
      index = Fictions::ShowcaseCursor.genre_index(session, @genre.id)
      @genre_showcase = Fictions::IndexShowcase.pick(pool, index)
      @genre_showcase_rotatable = pool.size > 1
    end

    def assign_genre_recent_releases
      exclude_ids = @skeleton.popular_top_eight_fiction_ids
      scope = Fictions::IndexVariablesManager.genre_recent_updates_excluding(
        @genre, exclude_ids: exclude_ids, filter: @page_filter
      )
      @pagy_genre_recent, @genre_recent_fictions = pagy(scope, limit: 12)
    end
  end
end
