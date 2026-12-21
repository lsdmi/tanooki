# frozen_string_literal: true

require 'test_helper'

class FictionsControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers
  include FictionPromoRailsHelper

  setup do
    sign_in users(:user_one)
    @fiction = fictions(:one)
    @fiction_two = fictions(:two)
    refresh_fictions_for_promo_rails
  end

  test 'should get show' do
    [@fiction, @fiction_two].each do |fiction|
      Rails.cache.delete("fiction_#{fiction.id}")
      get fiction_url(fiction)

      assert_response :success
      assert_template :show
    end
  end

  test 'should get index' do
    get fictions_path

    assert_response :success

    index_presenter = assigns(:index_presenter)

    assert_instance_of FictionIndexPresenter, index_presenter
    verify_fiction_index_presenter_lists(index_presenter)
  end

  test 'index renders navigation hub with writings storage and calendar' do
    get fictions_path

    assert_select '[aria-label="Писальня, сховище і календар"]', text: /Писальня/
    assert_select '[aria-label="Писальня, сховище і календар"]', text: /Сховище/
    assert_select '.fiction-genre-writings-banner', count: 0
  end

  test 'should destroy fiction' do
    assert_difference('Fiction.count', -1) { delete fiction_url(@fiction), as: :turbo_stream }

    assert_response :success
    assert_turbo_stream_flash_notice(I18n.t('fictions.notices.destroy_success'))
  end

  private

  def verify_fiction_index_presenter_lists(index_presenter)
    novelty_titles = [Fiction.find('two').title, Fiction.find('one').title]

    assert_equal novelty_titles, index_presenter.popular_novelty.map(&:title)
    # user_one hides 18+, so the adult fixture stays off this rail.
    assert_equal novelty_titles, index_presenter.most_reads.map(&:title)
  end
end
