# frozen_string_literal: true

require 'test_helper'

module Scanlators
  class MergedRedirectTest < ActiveSupport::TestCase
    test 'follows a short chain to the live team' do
      live = scanlators(:one)
      middle = deleted_team('middle-team', merged_into: live)
      source = deleted_team('source-team', merged_into: middle)

      assert_equal live, MergedRedirect.new(source.slug).target
    end

    test 'returns nothing for a deleted team that was not merged' do
      source = scanlators(:two)
      source.destroy!

      assert_nil MergedRedirect.new(source.slug).target
    end

    private

    def deleted_team(slug, merged_into:)
      scanlator = Scanlator.new(slug:, title: slug, description: 'Команда перекладу')
      scanlator.merged_into = merged_into
      scanlator.deleted_at = Time.current
      scanlator.save!(validate: false)
      scanlator
    end
  end
end
