# frozen_string_literal: true

require 'test_helper'

class ScanlatorsDuplicateTitleTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    sign_in users(:user_one)
  end

  test 'new team form looks up titles while typing' do
    get new_scanlator_url

    assert_response :success
    assert_select '[data-controller~="scanlator-title-lookup"]'
    assert_select '[data-scanlator-title-lookup-target="query"]'
  end

  test 'edit team form does not look up duplicates while typing' do
    get edit_scanlator_url(scanlators(:one))

    assert_response :success
    assert_select '[data-controller~="scanlator-title-lookup"]', count: 0
  end

  test 'lookup requires a signed-in user' do
    sign_out users(:user_one)
    get lookup_scanlators_url, params: { q: 'One' }

    assert_redirected_to new_user_session_path
  end

  test 'lookup lists matching teams with a link to the team page' do
    get lookup_scanlators_url, params: { q: 'One' }

    assert_response :success
    assert_select 'li', /One/
    assert_select "a[href='#{scanlator_path(scanlators(:one))}']", text: I18n.t('scanlators.duplicates.open')
  end

  test 'create is blocked when the title matches an existing team' do
    assert_no_difference('Scanlator.count') { post_scanlator(title: 'One!') }

    assert_response :unprocessable_content
    assert_select "input[name='scanlator[different_team]'][type='checkbox']"
  end

  test 'create is allowed when the different-team checkbox is ticked' do
    assert_difference('Scanlator.count') { post_scanlator(title: 'One', different_team: '1') }

    created = Scanlator.order(:id).last

    assert_equal 'One', created.title
    assert_redirected_to scanlator_path(created)
  end

  test 'blocked create keeps the way back to the chapter form' do
    sign_in User.find(101)
    post scanlators_url, params: {
      return_to: '/chapters/new?fiction=one',
      scanlator: new_scanlator_params(member_ids: [101], title: 'One')
    }

    assert_response :unprocessable_content
    assert_select 'input[type="hidden"][name="return_to"][value="/chapters/new?fiction=one"]'
  end

  test 'update is blocked when the new title matches another team' do
    patch scanlator_url(scanlators(:one)), params: {
      scanlator: { member_ids: [users(:user_one).id], title: 'Two' }
    }

    assert_response :unprocessable_content
    assert_equal 'One', scanlators(:one).reload.title
    assert_select "input[name='scanlator[different_team]'][type='checkbox']"
  end

  test 'update with the different-team checkbox can take an existing title' do
    patch scanlator_url(scanlators(:one)), params: {
      scanlator: { member_ids: [users(:user_one).id], title: 'Two', different_team: '1' }
    }

    assert_redirected_to scanlator_path(scanlators(:one))
    assert_equal 'Two', scanlators(:one).reload.title
  end

  test 'update without a title change is not blocked' do
    Scanlator.new(title: 'One', slug: 'one-copy').save!(validate: false)

    patch scanlator_url(scanlators(:one)), params: {
      scanlator: { member_ids: [users(:user_one).id], title: 'One', description: 'Оновлений опис' }
    }

    assert_redirected_to scanlator_path(scanlators(:one))
    assert_equal 'Оновлений опис', scanlators(:one).reload.description
  end

  private

  def uploaded_svg
    Rack::Test::UploadedFile.new(Rails.root.join('app/assets/images/logo-default.svg'), 'image/svg+xml')
  end

  def new_scanlator_params(member_ids: [users(:user_one).id], title: 'New Scanlator')
    { avatar: uploaded_svg, banner: uploaded_svg, member_ids:, title: }
  end

  def post_scanlator(**scanlator_attrs)
    post scanlators_url, params: { scanlator: new_scanlator_params.merge(scanlator_attrs) }
  end
end
