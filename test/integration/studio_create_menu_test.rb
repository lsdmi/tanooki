# frozen_string_literal: true

require 'test_helper'

# One «Створити» entry point in the Studio rail, and a user menu whose Studio links use the section URLs.
class StudioCreateMenuTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup { sign_in users(:user_one) }

  test 'the create menu sits above the rail on every section' do
    get studio_section_path(section: 'posts')

    assert_select 'aside details#studio-create summary', text: /Створити/
    assert_select 'aside turbo-frame#tabs'
  end

  test 'the create menu offers a work, a publication and a shelf' do
    get studio_index_path

    assert_select '#studio-create a[href=?]', new_fiction_path
    assert_select '#studio-create a[href=?]', new_publication_path
    assert_select '#studio-create a[href=?]', new_bookshelf_path
  end

  test 'the create menu offers a team' do
    get studio_index_path

    assert_select '#studio-create a[href=?]', new_scanlator_path
  end

  test 'the create menu is not re-rendered inside the tab frame' do
    get studio_index_path

    assert_select 'turbo-frame#tabs #studio-create', count: 0
  end

  test 'the user menu lists Studio sections by their clean URLs and current labels' do
    get studio_index_path

    assert_select '#accountDropdown2 a[href=?]', studio_section_path(section: 'posts'), text: 'Публікації'
    assert_select '#accountDropdown2 a[href=?]', studio_section_path(section: 'works'), text: 'Твори'
    assert_select '#accountDropdown2 a[href=?]', studio_section_path(section: 'access'), text: 'Доступ'
  end

  test 'the user menu no longer uses the old Studio labels' do
    get studio_index_path

    assert_select '#accountDropdown2', text: /Писальня|Блог/, count: 0
  end
end
