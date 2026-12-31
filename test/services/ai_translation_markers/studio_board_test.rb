# frozen_string_literal: true

require 'test_helper'

module AiTranslationMarkers
  class StudioBoardTest < ActiveSupport::TestCase
    setup do
      @fiction = fictions(:one)
      @own_pair = FictionScanlator.create!(fiction: @fiction, scanlator: scanlators(:two))
    end

    test 'a member sees only their own team pair' do
      board = StudioBoard.new(user: users(:user_two), fictions: [@fiction])

      ids = board.rows_for(@fiction).map { |row| row.scanlator.id }

      assert_equal [scanlators(:two).id], ids
    end

    test 'an admin sees every team pair on the fiction' do
      board = StudioBoard.new(user: users(:user_one), fictions: [@fiction])
      ids = board.rows_for(@fiction).map { |row| row.scanlator.id }

      assert_includes ids, scanlators(:one).id
      assert_includes ids, scanlators(:two).id
    end

    test 'an original has no rows' do
      FictionGenre.create!(fiction: @fiction, genre: genres(:original))
      board = StudioBoard.new(user: users(:user_one), fictions: [@fiction.reload])

      assert_empty board.rows_for(@fiction)
    end

    test 'a reminder is reported for the board when an old pair is still unspecified' do
      ChapterScanlator.create!(chapter: chapters(:one), scanlator: scanlators(:two))
      board = StudioBoard.new(user: users(:user_two), fictions: [@fiction])

      assert_predicate board, :reminder?
    end
  end
end
