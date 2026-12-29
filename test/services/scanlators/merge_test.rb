# frozen_string_literal: true

require 'test_helper'
require_relative 'merge_fixture'

module Scanlators
  class MergeTest < ActiveSupport::TestCase
    include MergeFixture

    setup do
      @admin = users(:user_one)
      @source = build_team('merge-source')
      @target = build_team('merge-target')
      @fiction = fictions(:one)
      @chapter = build_chapter(@fiction, 'merge-source-ch', 42)
      add_member(@source, users(:user_two))
      add_member(@target, users(:user_one))
      link_fiction(@source, @fiction)
      link_chapter(@source, @chapter)
    end

    test 'moves joins onto the target and retires the source' do
      Merge.call(source: @source, target: @target, admin: @admin)

      retired = Scanlator.with_deleted.find(@source.id)

      assert_predicate retired, :deleted?
      assert_equal @target.id, retired.merged_into_id
      assert_equal [@target.id], @chapter.reload.scanlators.ids
    end

    test 'the surviving team keeps the source fiction and member' do
      Merge.call(source: @source, target: @target, admin: @admin)

      assert_includes @target.reload.fiction_ids, @fiction.id
      assert_includes @target.user_ids, users(:user_two).id
      assert_nil Scanlator.find_by(id: @source.id)
    end

    test 'drops a join the target already has' do
      link_fiction(@target, @fiction)
      link_chapter(@target, @chapter)
      add_member(@target, users(:user_two))

      report = Merge.call(source: @source, target: @target, admin: @admin)

      assert_match(/chapter_scanlators moved 0 skipped 1/, report)
      assert_equal 1, ChapterScanlator.where(chapter_id: @chapter.id, scanlator_id: @target.id).count
    end

    test 'a chapter number already on the target rolls the merge back' do
      other = build_chapter(@fiction, 'merge-target-ch', 42)
      link_chapter(@target, other)

      error = assert_raises(Merge::Conflict) do
        Merge.call(source: @source, target: @target, admin: @admin)
      end

      assert_match(/chapter number/, error.message)
      assert_equal [@source.id], @chapter.reload.scanlators.ids
    end

    test 'dry run writes nothing' do
      report = with_dry_run { Merge.call(source: @source, target: @target, admin: @admin) }

      assert_match(/chapter_scanlators moved 1 skipped 0/, report)
      assert_equal [@source.id], @chapter.reload.scanlators.ids
      assert_nil @source.reload.deleted_at
    end

    test 'a second call reports that the team is already merged' do
      Merge.call(source: @source, target: @target, admin: @admin)

      report = Merge.call(source: Scanlator.with_deleted.find(@source.id), target: @target.reload, admin: @admin)

      assert_equal 'already merged', report
    end

    test 'fills a blank target field from the source' do
      @source.update_columns(telegram_id: 'sourceteam')
      @target.update_columns(telegram_id: nil)

      Merge.call(source: @source, target: @target, admin: @admin)

      assert_equal 'sourceteam', @target.reload.telegram_id
    end

    test 'refuses a non-admin' do
      assert_raises(ArgumentError) do
        Merge.call(source: @source, target: @target, admin: users(:user_two))
      end
    end

    private

    def with_dry_run
      previous = ENV.fetch('DRY_RUN', nil)
      ENV['DRY_RUN'] = '1'
      yield
    ensure
      ENV['DRY_RUN'] = previous
    end
  end
end
