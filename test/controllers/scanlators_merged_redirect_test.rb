# frozen_string_literal: true

require 'test_helper'

class ScanlatorsMergedRedirectTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @source = scanlators(:two)
    @target = scanlators(:one)
    @source.destroy!
    deleted = Scanlator.with_deleted.find(@source.id)
    deleted.merged_into = @target
    deleted.save!(validate: false)
  end

  test 'old team url redirects to the surviving team' do
    get scanlator_path(@source)

    assert_response :moved_permanently
    assert_redirected_to scanlator_path(@target)
  end

  test 'query string stays on the redirect' do
    get scanlator_path(@source, q: 'ніч')

    assert_response :moved_permanently
    assert_redirected_to scanlator_path(@target, q: 'ніч')
  end

  test 'edit of the old url redirects too' do
    sign_in users(:user_one)
    get edit_scanlator_path(@source)

    assert_response :moved_permanently
    assert_redirected_to edit_scanlator_path(@target)
  end

  test 'update of the old url redirects' do
    sign_in users(:user_one)
    patch scanlator_path(@source), params: { scanlator: { title: 'Hacked', member_ids: [1] } }

    assert_response :moved_permanently
    assert_redirected_to scanlator_path(@target)
  end

  test 'update of the old url does not rewrite the surviving team' do
    sign_in users(:user_one)
    patch scanlator_path(@source), params: { scanlator: { title: 'Hacked', member_ids: [1] } }

    assert_equal 'One', @target.reload.title
  end

  test 'destroy of the old url redirects and leaves the surviving team' do
    sign_in users(:user_one)
    delete scanlator_path(@source)

    assert_response :moved_permanently
    assert_redirected_to scanlator_path(@target)
  end

  test 'a missing slug is not found' do
    get scanlator_path('not-a-team')

    assert_response :not_found
  end
end
