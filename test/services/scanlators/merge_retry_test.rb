# frozen_string_literal: true

require 'test_helper'
require_relative 'merge_fixture'

module Scanlators
  class MergeRetryTest < ActiveSupport::TestCase
    include MergeFixture

    setup do
      @admin = users(:user_one)
      @source = build_team('retry-source')
      @target = build_team('retry-target')
      @fiction = fictions(:one)
      @chapter = build_chapter(@fiction, 'retry-source-ch', 11)
      link_chapter(@source, @chapter)
    end

    test 'a failed merge rolls back and the next call finishes' do
      merge = Merge.new(source: @source, target: @target, admin: @admin)
      def merge.retire_source
        raise 'boom'
      end

      assert_raises(RuntimeError) { merge.call }

      assert_equal [@source.id], @chapter.reload.scanlators.ids
      Merge.call(source: @source.reload, target: @target.reload, admin: @admin)

      assert_equal [@target.id], @chapter.reload.scanlators.ids
    end

    test 'a failed publish still leaves the source merged' do
      merge = Merge.new(source: @source, target: @target, admin: @admin)
      def merge.publish!
        raise 'publish failed'
      end

      assert_raises(RuntimeError) { merge.call }

      assert_predicate Scanlator.with_deleted.find(@source.id), :deleted?
    end

    test 'the next call after a failed publish finishes the merge' do
      merge = Merge.new(source: @source, target: @target, admin: @admin)
      def merge.publish!
        raise 'publish failed'
      end
      assert_raises(RuntimeError) { merge.call }

      retired = Scanlator.with_deleted.find(@source.id)
      Merge.call(source: retired, target: @target.reload, admin: @admin)

      assert_equal [@target.id], @chapter.reload.scanlators.ids
      assert_equal 'already merged', Merge.call(source: retired.reload, target: @target.reload, admin: @admin)
    end

    test 'finishes a merge when the chapter join was already moved' do
      ChapterScanlator.where(chapter: @chapter, scanlator: @source).update_all(scanlator_id: @target.id)

      Merge.call(source: @source.reload, target: @target.reload, admin: @admin)

      assert_equal [@target.id], @chapter.reload.scanlators.ids
      assert_predicate Scanlator.with_deleted.find(@source.id), :deleted?
    end
  end
end
