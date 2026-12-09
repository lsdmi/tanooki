# frozen_string_literal: true

require 'test_helper'

class TurboBatch2FictionSurfacesTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  test 'alphabetical catalog links escape the list turbo frame for fiction show' do
    get alphabetical_fictions_url

    assert_response :success
    assert_select '#fiction-list-page a[data-turbo-frame="_top"][href*="/fictions/"]', minimum: 1
    assert_no_match(/turbo:\s*false|data-turbo="false"/, extract_fiction_list_page_html)
  end

  test 'fictions index new releases escape turbo frame for fiction show' do
    get fictions_url

    assert_response :success
    assert_select '[aria-label="Нові релізи"] a[data-turbo-frame="_top"][href*="/fictions/"]', minimum: 1
  end

  test 'fiction show details browse links use Turbo Drive' do
    sign_in users(:user_one)
    fiction = fictions(:one)

    Rails.cache.delete("fiction_#{fiction.id}")
    get fiction_url(fiction)

    assert_response :success
    assert_no_match(/turbo:\s*false|data-turbo="false"/, extract_fiction_details_section_html)
  end

  test 'fiction show hero credit links use Turbo Drive' do
    sign_in users(:user_one)
    get fiction_url(fictions(:one))

    assert_response :success
    assert_no_match(/turbo:\s*false|data-turbo="false"/, extract_hero_html)
    assert_select 'section[aria-labelledby="fiction-title"] a[href*="/scanlators/"]'
  end

  test 'fictions index hot novelty cards link directly to fiction show with Turbo Drive' do
    get fictions_url

    assert_response :success
    assert_select 'section[aria-labelledby="fictions-index-hot-novelty"] a[href*="/fictions/"]', minimum: 1
    assert_select 'section[aria-labelledby="fictions-index-hot-novelty"] a[data-turbo="false"]', count: 0
  end

  test 'fiction details turbo stream replaces details without flash frame streams' do
    fiction = fictions(:two)

    get details_fiction_url(fiction, format: :turbo_stream)

    assert_response :success
    assert_select 'turbo-stream[action="replace"][target="fiction_details"]', count: 1
    assert_no_match(/target="application-notice"/, response.body)
  end

  private

  def extract_fiction_list_page_html
    response.body[%r{turbo-frame[^>]*id="fiction-list-page"[^>]*>.*?</turbo-frame>}m] || ''
  end

  def extract_fiction_details_section_html
    response.body[%r{class="fiction-details.*?</div>\s*</div>\s*</div>}m] || ''
  end

  def extract_hero_html
    response.body[%r{<section[^>]*aria-labelledby="fiction-title".*?</section>}m] || ''
  end
end
