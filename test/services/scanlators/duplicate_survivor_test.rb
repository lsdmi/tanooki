# frozen_string_literal: true

require 'test_helper'
require_relative 'merge_fixture'

module Scanlators
  class DuplicateSurvivorTest < ActiveSupport::TestCase
    include MergeFixture

    test 'keeps the team with more released chapters' do
      short = row_for(build_team('survivor-short', title: 'Short'), chapters: 1, members: 9)
      long = row_for(build_team('survivor-long', title: 'Long'), chapters: 9, members: 1)

      assert_equal long.scanlator, DuplicateSurvivor.call([short, long])
    end

    test 'keeps more members when the chapter counts match' do
      quiet = row_for(build_team('survivor-quiet', title: 'Quiet'), chapters: 4, members: 1)
      crowded = row_for(build_team('survivor-crowded', title: 'Crowded'), chapters: 4, members: 8)

      assert_equal crowded.scanlator, DuplicateSurvivor.call([quiet, crowded])
    end

    test 'keeps the smaller id when chapters and members match' do
      older = build_team('survivor-older', title: 'Older')
      newer = build_team('survivor-newer', title: 'Newer')
      rows = [row_for(newer, chapters: 2, members: 2), row_for(older, chapters: 2, members: 2)]

      assert_equal older, DuplicateSurvivor.call(rows)
    end

    test 'a clean slug does not beat more chapters' do
      clean = row_for(build_team('clean-keep', title: 'Clean'), chapters: 1, members: 1)
      uuid = row_for(
        build_team('clean-keep-aaaaaaaa-bbbb-cccc-dddd-eeeeeeeeeeee', title: 'Clean'),
        chapters: 8,
        members: 1
      )

      assert_equal uuid.scanlator, DuplicateSurvivor.call([clean, uuid])
      assert DuplicateSurvivor.clean_slug_elsewhere?([clean, uuid], uuid.scanlator)
    end

    private

    def row_for(scanlator, chapters:, members:)
      DuplicateGroups::Row.new(scanlator, members:, fictions: 0, chapters:)
    end
  end
end
