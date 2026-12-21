# frozen_string_literal: true

require 'test_helper'

class BookshelvesShowSurfaceTest < ActionDispatch::IntegrationTest
  setup do
    @bookshelf = bookshelves(:one)
  end

  test 'show drops the fiction picker' do
    get bookshelf_url(@bookshelf.sqid)

    assert_select '[data-controller="fiction-picker"]', count: 0
    assert_select '#fiction_details_frame', count: 0
  end

  test 'show has no copy-link control' do
    get bookshelf_url(@bookshelf.sqid)

    assert_select '[data-controller="share-link"]', count: 0
    assert_select '[data-action="share-link#copyUrl"]', count: 0
  end

  test 'show uses the home showcase theme' do
    get bookshelf_url(@bookshelf.sqid)

    assert_select '.home-theme'
    assert_select '.home-backdrop', count: 0
  end

  test 'show links author to profile' do
    get bookshelf_url(@bookshelf.sqid)

    assert_select 'header a[href=?]', profile_path(@bookshelf.user_sqid)
  end
end
