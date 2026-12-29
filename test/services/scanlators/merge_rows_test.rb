# frozen_string_literal: true

require 'test_helper'
require_relative 'merge_fixture'

module Scanlators
  class MergeRowsTest < ActiveSupport::TestCase
    include MergeFixture

    setup do
      @admin = users(:user_one)
      @source = build_team('rows-source')
      @target = build_team('rows-target')
      @fiction = fictions(:one)
      @chapter = build_chapter(@fiction, 'rows-source-ch', 7)
      link_chapter(@source, @chapter)
    end

    test 'moves a telegram post onto the target' do
      link_post(@source, @chapter)

      Merge.call(source: @source, target: @target, admin: @admin)

      assert ScanlatorChapterPost.exists?(scanlator: @target, chapter: @chapter)
      assert_not ScanlatorChapterPost.exists?(scanlator_id: @source.id, chapter: @chapter)
    end

    test 'drops a telegram post the target already has' do
      link_post(@source, @chapter)
      link_post(@target, @chapter)

      report = Merge.call(source: @source, target: @target, admin: @admin)

      assert_match(/scanlator_chapter_posts moved 0 skipped 1/, report)
      assert_equal 1, ScanlatorChapterPost.where(chapter: @chapter, scanlator: @target).count
    end

    test 'moves a contest entry onto the target' do
      entry = contest_entries(:accepted)
      entry.update_columns(scanlator_id: @source.id)

      Merge.call(source: @source, target: @target, admin: @admin)

      assert_equal @target.id, entry.reload.scanlator_id
    end

    test 'keeps api access for a member who stays on the surviving team' do
      member = users(:user_two)
      add_member(@source, member)
      token = ApiToken.issue!(user: member, name: 'Merge', scopes: ApiToken::DEFAULT_SCOPES)

      Merge.call(source: @source, target: @target, admin: @admin)

      assert_includes @target.reload.user_ids, member.id
      assert_nil token.reload.revoked_at
    end

    test 'stamps telegram posts when the target takes a channel from the source' do
      @source.update_columns(telegram_id: 'sourceteam')
      @target.update_columns(telegram_id: nil)

      Merge.call(source: @source, target: @target, admin: @admin)

      assert_equal 'sourceteam', @target.reload.telegram_id
      assert ScanlatorChapterPost.exists?(scanlator: @target, chapter: @chapter)
    end
  end
end
