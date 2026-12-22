# frozen_string_literal: true

require 'test_helper'

class ScanlatorsMemberOptionsTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  test 'new form searches members instead of listing every user' do
    sign_in users(:user_one)
    get new_scanlator_url

    assert_select 'select[name="scanlator[member_ids][]"][data-controller="slim-fiction-search"]'
    assert_select 'select[name="scanlator[member_ids][]"] option', count: 1
    assert_select 'select[name="scanlator[member_ids][]"] option[value=?]', users(:user_two).id.to_s, count: 0
  end

  test 'edit form keeps current members as selected options' do
    sign_in users(:user_one)
    get edit_scanlator_url(scanlators(:one))

    assert_select 'select[name="scanlator[member_ids][]"] option[value=?][selected]', users(:user_one).id.to_s
    assert_select 'select[name="scanlator[member_ids][]"] option[value=?]', users(:user_two).id.to_s, count: 0
  end

  test 'member_options returns matching users' do
    sign_in users(:user_one)
    get member_options_scanlators_url, params: { q: 'Two' }, as: :json

    assert_response :success
    assert_includes response.parsed_body.pluck('text'), users(:user_two).name
  end

  test 'member_options requires login' do
    get member_options_scanlators_url, params: { q: 'John' }, as: :json

    assert_response :unauthorized
  end
end
