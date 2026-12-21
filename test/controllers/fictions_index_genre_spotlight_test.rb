# frozen_string_literal: true

require 'test_helper'

class FictionsIndexGenreSpotlightTest < ActionDispatch::IntegrationTest
  setup do
    @fantasy = genres(:one)
    @history = genres(:two)
    @shared = fictions(:one)
    @history_only = fictions(:two)
    FictionGenre.where(genre_id: [@fantasy.id, @history.id, genres(:three).id]).delete_all
    @shared.genres << @fantasy
    @history_only.genres << @history
    set_public_time(chapters(:two), 1.hour.ago)
    set_public_time(chapters(:three), 2.hours.ago)
    Rails.cache.delete(Fictions::IndexGenreSpotlight.cache_key)
  end

  test 'catalog keeps genre chips and drops the genre tile section' do
    get fictions_path

    assert_select '#fictions-index-genres', count: 0
    assert_select 'nav[aria-label="Жанри"] a[href=?]', fiction_genre_fictions_path(@fantasy), text: @fantasy.name
    assert_select 'nav[aria-label="Жанри"] a[href=?]', alphabetical_fictions_path, text: 'Усі жанри'
  end

  test 'genre chips hide when no ranked genres exist' do
    FictionGenre.where(genre_id: [@fantasy.id, @history.id, genres(:three).id]).delete_all
    Rails.cache.delete(Fictions::IndexGenreSpotlight.cache_key)

    get fictions_path

    assert_select 'nav[aria-label="Жанри"]', count: 0
  end

  private

  def set_public_time(chapter, time)
    attrs = {
      created_at: time,
      published_at: nil,
      scanlator_ids: chapter.scanlators.ids.presence || [scanlators(:one).id]
    }
    attrs[:content] = ('a' * 500) if chapter.content.blank? ||
                                     chapter.content.body.to_plain_text.length < 500
    chapter.update!(attrs)
  end
end
