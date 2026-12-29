# frozen_string_literal: true

require 'test_helper'
require_relative 'merge_fixture'

module Scanlators
  class ClaimCleanSlugTest < ActiveSupport::TestCase
    include MergeFixture

    UUID = '9012a7a8-f286-40d2-8f24-374632cf5d6e'

    test 'renames a uuid slug and redirects the old one' do
      team = build_team("clean-title-#{UUID}", title: 'Clean Title')

      ClaimCleanSlug.new(team).call

      assert_equal 'clean-title', team.reload.slug
      assert_equal team, MergedRedirect.new("clean-title-#{UUID}").target
    end

    test 'leaves the slug when the clean one is taken by another live team' do
      team = build_team("taken-title-#{UUID}", title: 'Taken Title')
      build_team('taken-title', title: 'Taken Title')

      ClaimCleanSlug.new(team).call

      assert_equal "taken-title-#{UUID}", team.reload.slug
    end

    test 'takes the clean slug held only by the merge source' do
      source = build_team('held-title', title: 'Held Title')
      target = build_team("held-title-#{UUID}", title: 'Held Title')
      source.destroy!
      retired = Scanlator.with_deleted.find(source.id)
      retired.update_columns(merged_into_id: target.id)

      ClaimCleanSlug.new(target, held_by: retired.reload).call

      assert_equal 'held-title', target.reload.slug
      assert_equal "held-title-merged-#{source.id}", retired.reload.slug
      assert_equal target, MergedRedirect.new("held-title-#{UUID}").target
    end

    test 'merge claims the clean slug from the source' do
      source = build_team('merge-held', title: 'Merge Held')
      target = build_team("merge-held-#{UUID}", title: 'Merge Held')

      Merge.call(source:, target:, admin: users(:user_one))

      retired = Scanlator.with_deleted.find(source.id)

      assert_equal 'merge-held', target.reload.slug
      assert_equal "merge-held-merged-#{source.id}", retired.slug
    end

    test 'merge keeps the old uuid and service slugs as redirects' do
      source = build_team('merge-held', title: 'Merge Held')
      target = build_team("merge-held-#{UUID}", title: 'Merge Held')

      Merge.call(source:, target:, admin: users(:user_one))

      retired = Scanlator.with_deleted.find(source.id)

      assert_equal target.reload, MergedRedirect.new(retired.slug).target
      assert_equal target, MergedRedirect.new("merge-held-#{UUID}").target
    end
  end
end
