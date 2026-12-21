# frozen_string_literal: true

require 'test_helper'

class FictionsShowAboutLayoutTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    sign_in users(:user_one)
    @fiction = fictions(:one)
  end

  test 'About holds the description and notices, then the sidebar, then the ad' do
    scanlators(:one).update!(notice: 'Нові розділи щосуботи')

    get fiction_url(@fiction)

    assert_select '#fiction-panel-about #fiction-description.line-clamp-6', text: @fiction.description
    ids = css_select('#fiction-panel-about h2[id]').pluck('id')
    # on-bookshelves appears only for sized shelves; presence is covered in FictionOnBookshelvesTest.
    expected = %w[fiction-description-title fiction-notices-title fiction-rating-title fiction-shelves-title]
    expected = expected.dup.insert(3, 'fiction-on-bookshelves-title') if ids.include?('fiction-on-bookshelves-title')

    assert_equal expected, ids
  end

  test 'mobile About opens on the description before the rating' do
    get fiction_url(@fiction)

    assert_select '#fiction-panel-about > div > .order-1 #fiction-description'
    assert_select '#fiction-panel-about > div > aside.order-2 #fiction-rating-title'
  end

  test 'the main ad follows the sidebar in the markup so it comes last on mobile' do
    get fiction_url(@fiction)

    blocks = css_select('#fiction-panel-about > div > *').map { |node| node['class'].to_s }

    assert_match(/fiction-show__ad--main/, blocks.last)
    assert(blocks.any? { |classes| classes.include?('lg:row-span-2') })
  end
end
