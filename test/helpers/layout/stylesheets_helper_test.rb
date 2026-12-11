# frozen_string_literal: true

require 'test_helper'

module Layout
  class StylesheetsHelperTest < ActionView::TestCase
    include Devise::Test::IntegrationHelpers
    include Layout::StylesheetsHelper
    include Layout::AdultContentHelper

    setup do
      @controller = ApplicationController.new
      @request = ActionDispatch::TestRequest.create
      @controller.request = @request
      @session = {}
    end

    def current_user
      nil
    end

    attr_reader :session

    test 'global stylesheet list is empty' do
      assert_empty global_stylesheets
    end

    test 'chapter show loads reader actiontext and adult disclaimer sheets' do
      chapter = chapters(:one)
      chapter.fiction.update!(content_rating: :eighteen)
      assign_controller(:chapters, :show, chapter: chapter, fiction: chapter.fiction)

      assert_equal %w[actiontext chapters_reader home_showcase adult_content_disclaimer], page_stylesheets
    end

    test 'fiction show loads adult disclaimer only when gate is active' do
      fiction = fictions(:one)
      fiction.update!(content_rating: :eighteen)
      assign_controller(:fictions, :show, fiction: fiction)

      assert_equal %w[home_showcase adult_content_disclaimer], page_stylesheets
    end

    test 'sixteen fiction show does not load adult disclaimer styles' do
      fiction = fictions(:two)
      assign_controller(:fictions, :show, fiction: fiction)

      assert_equal %w[home_showcase], page_stylesheets
    end

    test 'studio index loads sweetalert styles deferred' do
      assign_controller(:studio, :index)

      assert_equal %w[sweetal2], page_stylesheets
      assert deferred_page_stylesheet?('sweetal2')
    end

    test 'fiction show with reader support card does not load chapters_reader' do
      fiction = fictions(:one)
      fiction.scanlators.first.update!(bank_url: 'https://send.monobank.ua/jar/example')
      assign_controller(:fictions, :show, fiction: fiction)

      assert_not_includes page_stylesheets, 'chapters_reader'
    end

    test 'library index has no optional feature stylesheets' do
      assign_controller(:library, :index)

      assert_empty page_stylesheets
    end

    test 'chapter form loads slimselect and flatpickr overrides' do
      assign_controller(:chapters, :new)

      assert_equal %w[slimselect flatpickr_overrides], page_stylesheets
    end

    test 'pagy stylesheet loads deferred when a pagy assign is present' do
      assign_controller(:fictions, :index, pagy: Pagy.new(count: 20, page: 1, limit: 10))

      assert_equal %w[pagy home_showcase], page_stylesheets
      assert deferred_page_stylesheet?('pagy')
      assert deferred_page_stylesheet?('catalog_storage')
    end

    test 'adsense slot stylesheet loads when adblock check is on' do
      define_singleton_method(:adsense_adblock_check?) { true }
      assign_controller(:home, :index)

      assert_equal %w[home_showcase adsense_slots], page_stylesheets
      assert deferred_page_stylesheet?('adsense_slots')
      assert_not deferred_page_stylesheet?('adult_content_disclaimer')
    end

    test 'global page stylesheets load deferred' do
      define_singleton_method(:adsense_adblock_check?) { true }
      assign_controller(:home, :index)

      assert(%w[pagy sweetal2 bookshelves_hub].all? { |sheet| deferred_page_stylesheet?(sheet) })
    end

    test 'deferred page stylesheet uses print media with onload flip to all' do
      define_singleton_method(:adsense_adblock_check?) { true }
      assign_controller(:home, :index)
      html = CGI.unescapeHTML(page_stylesheet_link_tag('adsense_slots'))
      print_tag = html[/link[^>]*media="print"[^>]*/]

      assert_includes print_tag, "onload=\"this.media='all'\""
      assert_includes print_tag, 'data-turbo-track="dynamic"'
      assert_includes html, '<noscript>'
    end

    test 'blocking page stylesheet keeps default media' do
      fiction = fictions(:one)
      fiction.update!(content_rating: :eighteen)
      assign_controller(:fictions, :show, fiction: fiction)
      html = page_stylesheet_link_tag('adult_content_disclaimer')

      assert_not_includes html, 'media="print"'
      assert_includes html, 'adult_content_disclaimer'
    end

    private

    def assign_controller(name, action, chapter: nil, fiction: nil, **extra_assigns)
      @controller.instance_variable_set(:@_action_name, action)
      @controller.instance_variable_set(:@_request, @request)
      @controller.define_singleton_method(:controller_name) { name.to_s }
      @controller.define_singleton_method(:controller_path) { name.to_s }
      @controller.define_singleton_method(:action_name) { action.to_s }
      view_assigns = extra_assigns.stringify_keys
      view_assigns['chapter'] = chapter if chapter
      view_assigns['fiction'] = fiction if fiction
      @controller.define_singleton_method(:view_assigns) { view_assigns }
    end
  end
end
