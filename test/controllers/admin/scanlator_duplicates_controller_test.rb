# frozen_string_literal: true

require 'test_helper'
require_relative '../../services/scanlators/merge_fixture'

module Admin
  class ScanlatorDuplicatesControllerTest < ActionDispatch::IntegrationTest
    include Devise::Test::IntegrationHelpers
    include Scanlators::MergeFixture

    setup do
      @admin = users(:user_one)
      sign_in @admin
    end

    test 'an admin sees a candidate group and which team would survive' do
      keep = listed('dup-keep', 'Спільна команда')
      listed('dup-drop', 'Спільна команда')
      chapter = build_chapter(fictions(:one), 'dup-keep-ch', 1)
      link_chapter(keep, chapter)

      get admin_scanlator_duplicates_url

      assert_response :success
      assert_select 'h2', text: 'Спільна команда'
      assert_select 'li', text: /Залишиться ця команда/
    end

    test 'not a duplicate hides the pair' do
      left = listed('dup-left', 'Інша команда')
      right = listed('dup-right', 'Інша команда')

      post dismiss_admin_scanlator_duplicates_url, params: { scanlator_ids: [left.id, right.id] }
      follow_redirect!

      assert_equal [left.id, right.id].minmax, ScanlatorDuplicateDismissal.pick(:scanlator_id, :other_scanlator_id)
      assert_select 'h2', text: 'Інша команда', count: 0
    end

    test 'merge moves the other team onto the one that survives' do
      target = listed('dup-target', 'Злита команда')
      source = listed('dup-source', 'Злита команда')
      attach_art(source)
      chapter = build_chapter(fictions(:one), 'dup-target-ch', 1)
      link_chapter(target, chapter)
      moved = build_chapter(fictions(:one), 'dup-source-ch', 2)
      link_chapter(source, moved)

      post merge_admin_scanlator_duplicates_url, params: { scanlator_ids: [source.id, target.id] }

      assert_redirected_to admin_scanlator_duplicates_path
      assert_equal [target.id], moved.reload.scanlators.ids
      assert_predicate Scanlator.with_deleted.find(source.id), :deleted?
    end

    test 'ids that are not a current group are left alone' do
      post merge_admin_scanlator_duplicates_url, params: { scanlator_ids: [scanlators(:one).id, scanlators(:two).id] }

      assert_redirected_to admin_scanlator_duplicates_path
      assert_equal 0, ScanlatorDuplicateDismissal.count
      assert_nil scanlators(:one).reload.deleted_at
    end

    test 'an admin sees the clean slug hint when the surviving team sits on a uuid' do
      keep = listed('hint-keep-aaaaaaaa-bbbb-cccc-dddd-eeeeeeeeeeee', 'Підказка slug')
      listed('hint-clean', 'Підказка slug')
      link_chapter(keep, build_chapter(fictions(:one), 'hint-keep-ch', 1))

      get admin_scanlator_duplicates_url

      assert_response :success
      assert_select 'p', text: /Чистий slug зараз в іншої картки/
    end

    test 'a chapter number conflict leaves the group in the list' do
      target = listed('conflict-keep', 'Конфліктна команда')
      source = listed('conflict-drop', 'Конфліктна команда')
      link_chapter(target, build_chapter(fictions(:one), 'conflict-keep-ch', 7))
      link_chapter(source, build_chapter(fictions(:one), 'conflict-drop-ch', 7))

      post merge_admin_scanlator_duplicates_url, params: { scanlator_ids: [source.id, target.id] }
      follow_redirect!

      assert_nil source.reload.deleted_at
      assert_select 'h2', text: 'Конфліктна команда'
    end

    test 'a reader is sent home' do
      sign_in users(:user_two)

      get admin_scanlator_duplicates_url

      assert_redirected_to root_path
    end

    test 'a guest is sent to sign in' do
      sign_out @admin

      get admin_scanlator_duplicates_url

      assert_redirected_to new_user_session_path
    end

    private

    def listed(slug, title)
      build_team(slug, title:)
    end
  end
end
