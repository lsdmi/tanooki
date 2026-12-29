# frozen_string_literal: true

require 'test_helper'
require_relative 'merge_fixture'

module Scanlators
  class DuplicateGroupsTest < ActiveSupport::TestCase
    include MergeFixture

    test 'groups live teams whose titles match after normalization' do
      left = build_team('dup-left', title: 'Fate UA!')
      right = build_team('dup-right', title: 'fate ua')

      group = DuplicateGroups.new.call.find { |rows| rows.map(&:slug).include?(left.slug) }

      assert_equal [left.slug, right.slug].sort, group.map(&:slug).sort
    end

    test 'does not group on a blank normalized title' do
      build_team('blank-a', title: '!!!')
      build_team('blank-b', title: '...')

      slugs = DuplicateGroups.new.call.flatten.map(&:slug)

      assert_not_includes slugs, 'blank-a'
      assert_not_includes slugs, 'blank-b'
    end

    test 'a dismissed pair does not come back' do
      left = build_team('gone-pair-a', title: 'Shared Team')
      right = build_team('gone-pair-b', title: 'Shared Team')
      ScanlatorDuplicateDismissal.dismiss([left, right], user: users(:user_one))

      slugs = DuplicateGroups.new.call.flatten.map(&:slug)

      assert_not_includes slugs, 'gone-pair-a'
      assert_not_includes DuplicateGroups.new.to_tsv, 'gone-pair-a'
    end

    test 'dismissing one pair of three still linked teams keeps the group' do
      first = build_team('chain-keep-a', title: 'Chain Team')
      second = build_team('chain-keep-b', title: 'Chain Team')
      third = build_team('chain-keep-c', title: 'Chain Team')
      ScanlatorDuplicateDismissal.dismiss([second, third], user: users(:user_one))

      group = DuplicateGroups.new.call.find { |rows| rows.map(&:slug).include?(first.slug) }

      assert_equal %w[chain-keep-a chain-keep-b chain-keep-c], group.map(&:slug).sort
    end

    test 'dismissing every pair hides a three-team group' do
      teams = [
        build_team('all-gone-a', title: 'Gone Team'),
        build_team('all-gone-b', title: 'Gone Team'),
        build_team('all-gone-c', title: 'Gone Team')
      ]
      ScanlatorDuplicateDismissal.dismiss(teams, user: users(:user_one))

      slugs = DuplicateGroups.new.call.flatten.map(&:slug)

      assert_empty slugs.grep(/\Aall-gone-/)
    end

    test 'skips a merged team' do
      keep = build_team('gone-a', title: 'Shared Team')
      gone = build_team('gone-b', title: 'Shared Team')
      Merge.call(source: gone, target: keep, admin: users(:user_one))

      slugs = DuplicateGroups.new.call.flatten.map(&:slug)

      assert_not_includes slugs, 'gone-a'
      assert_not_includes slugs, 'gone-b'
    end

    test 'reports members fictions chapters and uuid slug' do
      team = build_team('report-team', title: 'Report Team')
      other = build_team('report-team-uuid-aaaaaaaa-bbbb-cccc-dddd-eeeeeeeeeeee', title: 'Report Team')
      add_member(team, users(:user_one))
      link_fiction(team, fictions(:one))
      chapter = build_chapter(fictions(:one), 'report-ch', 1)
      link_chapter(team, chapter)

      rows = DuplicateGroups.new.call.flatten.index_by(&:slug)
      row = rows.fetch('report-team')

      assert_equal [1, 1, 1, false], [row.members, row.fictions, row.chapters, row.uuid?]
      assert_predicate rows.fetch(other.slug), :uuid?
    end

    test 'find returns the current group and ignores a stale id set' do
      left = build_team('find-left', title: 'Find Team')
      right = build_team('find-right', title: 'Find Team')

      found = DuplicateGroups.find([right.id, left.id])

      assert_equal [left.id, right.id].sort, found.map(&:id).sort
      assert_nil DuplicateGroups.find([scanlators(:one).id, scanlators(:two).id])
    end
  end
end
