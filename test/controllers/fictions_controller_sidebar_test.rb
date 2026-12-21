# frozen_string_literal: true

require 'test_helper'

class FictionsControllerSidebarTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    sign_in users(:user_one)
    @fiction = fictions(:one)
  end

  test 'show defers sidebar stats in lazy turbo frame when ranks cache is cold' do
    Rails.cache.delete("fiction-#{@fiction.slug}-ranks")

    get fiction_url(@fiction)

    assert_select 'turbo-frame#fiction_sidebar_stats[loading="lazy"][src=?]', sidebar_stats_fiction_path(@fiction)
    assert_not_includes response.body, 'Відзнаки та нагороди'
  end

  test 'show inlines honors from warm ranks cache without a lazy frame' do
    seed_comedy_rank_one!
    get fiction_url(@fiction)

    assert_select 'turbo-frame#fiction_sidebar_stats', 0
    assert_select '#fiction-honors-title', text: 'Відзнаки та нагороди'
    assert_select 'a[href="/fictions/genres/comedy"] img[src*="badges/thumbs/comedy"][width="40"][height="40"]'
  ensure
    clear_ranks_cache!
  end

  test 'show omits honors and the lazy frame when warm ranks cache is empty' do
    Rails.cache.write("fiction-#{@fiction.slug}-ranks", {})

    get fiction_url(@fiction)

    assert_select 'turbo-frame#fiction_sidebar_stats', 0
    assert_not_includes response.body, 'Відзнаки та нагороди'
  ensure
    clear_ranks_cache!
  end

  test 'show defers similar fictions in lazy turbo frame with a loading placeholder height' do
    get fiction_url(@fiction)

    assert_select 'turbo-frame#fiction_similar[loading="lazy"][src=?]', similar_fictions_fiction_path(@fiction)
    assert_select 'turbo-frame#fiction_similar #fiction-similar-loading-title', text: 'Схожі твори'
    assert_select 'turbo-frame#fiction_similar .book-object', count: 6
  end

  test 'sidebar_stats frame renders honors for ranked genres with badge artwork' do
    seed_comedy_rank_one!
    get sidebar_stats_fiction_url(@fiction)

    assert_select 'turbo-frame#fiction_sidebar_stats #fiction-honors-title', text: 'Відзнаки та нагороди'
    assert_select '#fiction_sidebar_stats a[href="/fictions/genres/comedy"]', text: /#1/
    assert_select '#fiction_sidebar_stats img[src*="badges/thumbs/comedy"][loading="lazy"][width="40"][height="40"]'
  ensure
    clear_ranks_cache!
  end

  test 'sidebar_stats honors chip uses high-contrast tone for rank one' do
    seed_comedy_rank_one!
    get sidebar_stats_fiction_url(@fiction)

    assert_select '#fiction_sidebar_stats span.text-amber-300', text: '#1'
  ensure
    clear_ranks_cache!
  end

  test 'sidebar_stats frame stays empty without ranks' do
    Rails.cache.write("fiction-#{@fiction.slug}-ranks", {})

    get sidebar_stats_fiction_url(@fiction)

    assert_select 'turbo-frame#fiction_sidebar_stats section', 0
  ensure
    Rails.cache.delete("fiction-#{@fiction.slug}-ranks")
  end

  test 'similar_fictions frame renders recommendations' do
    fictions(:two).update!(chapter_count: 1)
    get similar_fictions_fiction_url(@fiction)

    assert_response :success
    assert_select 'turbo-frame#fiction_similar #fiction-similar-title', text: 'Схожі твори'
  end

  test 'similar_fictions frame omits age badges on covers' do
    fictions(:two).update!(chapter_count: 1, content_rating: :sixteen)
    get similar_fictions_fiction_url(@fiction)

    assert_select 'turbo-frame#fiction_similar .book-object-cover span', text: '16+', count: 0
  end

  test 'similar_fictions frame links to related titles' do
    fictions(:two).update!(chapter_count: 1)
    get similar_fictions_fiction_url(@fiction)

    assert_includes response.body, fiction_path(fictions(:two))
  end

  test 'similar_fictions frame links escape turbo frame for full-page navigation' do
    fictions(:two).update!(chapter_count: 1)
    get similar_fictions_fiction_url(@fiction)

    assert_select 'turbo-frame#fiction_similar a[data-turbo-frame="_top"][href*="/fictions/"]', minimum: 1
  end

  test 'similar_fictions frame stays empty when no other work has chapters' do
    get similar_fictions_fiction_url(@fiction)

    assert_select 'turbo-frame#fiction_similar #fiction-similar-title', 0
  end

  private

  def seed_comedy_rank_one!
    Genre.create!(name: 'Комедія', slug: 'comedy')
    Rails.cache.write("fiction-#{@fiction.slug}-ranks", { 'Комедія' => 1, 'Жанр Альфа' => 2 })
  end

  def clear_ranks_cache!
    Rails.cache.delete("fiction-#{@fiction.slug}-ranks")
  end
end
