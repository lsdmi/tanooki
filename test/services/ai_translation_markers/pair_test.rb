# frozen_string_literal: true

require 'test_helper'

module AiTranslationMarkers
  class PairTest < ActiveSupport::TestCase
    test 'assisted translation is marked' do
      pair = fiction_scanlators(:one)
      pair.update!(ai_assist: 'assisted')

      assert_predicate Pair.new(pair), :marked?
    end

    test 'none and unspecified are not marked' do
      pair = fiction_scanlators(:one)

      assert_not Pair.new(pair).marked?

      pair.update!(ai_assist: 'none')

      assert_not Pair.new(pair.reload).marked?
    end

    test 'an original is never marked even if the row says assisted' do
      fiction = fictions(:one)
      FictionGenre.create!(fiction:, genre: genres(:original))
      pair = fiction_scanlators(:one)
      pair.update_columns(ai_assist: 'assisted')

      assert_not Pair.new(pair.reload).marked?
    end

    test 'a loaded original genre skips the extra exists query' do
      fiction = fictions(:one)
      FictionGenre.create!(fiction:, genre: genres(:original))
      fiction.genres.load

      assert Pair.original?(fiction)
    end
  end
end
