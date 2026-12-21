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
    # Distinct public times so genre ranking is stable (tied MAX would skip the later genre's covers).
    set_public_time(chapters(:two), 1.hour.ago)
    set_public_time(chapters(:three), 2.hours.ago)
    Rails.cache.delete(Fictions::IndexGenreSpotlight.cache_key)
  end

  test 'renders genres after fanfictions' do
    genres(:fanfiction).tap do |genre|
      @shared.genres << genre unless @shared.genres.exists?(genre.id)
    end
    Rails.cache.delete(Fictions::IndexVariablesManager.fanfiction_ids_cache_key)

    get fictions_path

    assert_operator response.body.index('fictions-index-genres'),
                    :>,
                    response.body.index('fictions-index-fanfictions')
  end

  test 'header names genres and links to the alphabetical catalog' do
    get fictions_path

    assert_select '#fictions-index-genres', text: 'Жанри'
    assert_select "[aria-labelledby='fictions-index-genres'] a[href='#{alphabetical_fictions_path}']",
                  text: /Більше/
  end

  test 'lists genre tiles with cover stacks and work counts' do
    get fictions_path

    assert_select '[aria-labelledby="fictions-index-genres"] a[href=?]',
                  fiction_genre_fictions_path(@fantasy),
                  text: /#{@fantasy.name}/
    assert_select '[aria-labelledby="fictions-index-genres"]',
                  text: /творів/
    assert_select '[aria-labelledby="fictions-index-genres"] .genre-cover-slot', minimum: 1
  end

  test 'genre tiles keep stacked covers and centered titles' do
    get fictions_path

    assert_select '[aria-labelledby="fictions-index-genres"] [data-rail-picture]', minimum: 1
    assert_select '[aria-labelledby="fictions-index-genres"] .bg-amber-400\\/15', count: 0
    assert_select '[aria-labelledby="fictions-index-genres"] a.text-center', minimum: 1
  end

  test 'genre tiles stay compact on small screens' do
    get fictions_path

    phone_card = '[aria-labelledby="fictions-index-genres"] .lg\\:hidden ' \
                 '.snap-start.w-\\[calc\\(\\(100\\%-2rem\\)\\/2\\.6\\)\\]'

    assert_select '[aria-labelledby="fictions-index-genres"] a.text-left', count: 0
    assert_select '[aria-labelledby="fictions-index-genres"] .sm\\:max-w-\\[148px\\]', minimum: 1
    assert_select phone_card, minimum: 1
  end

  test 'genre cover stacks keep a tall aspect on the phone rail' do
    get fictions_path

    assert_select '[aria-labelledby="fictions-index-genres"] .lg\\:hidden .aspect-\\[7\\/6\\]', minimum: 1
  end

  test 'a single genre cover uses the solo slot' do
    get fictions_path

    assert_select '[aria-labelledby="fictions-index-genres"] .genre-cover-slot[data-slot="solo"]', minimum: 1
  end

  test 'hides the section when no ranked genres exist' do
    FictionGenre.where(genre_id: [@fantasy.id, @history.id, genres(:three).id]).delete_all
    Rails.cache.delete(Fictions::IndexGenreSpotlight.cache_key)

    get fictions_path

    assert_select '#fictions-index-genres', count: 0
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
