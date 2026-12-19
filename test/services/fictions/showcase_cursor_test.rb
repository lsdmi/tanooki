# frozen_string_literal: true

require 'test_helper'

module Fictions
  class ShowcaseCursorTest < ActiveSupport::TestCase
    test 'advances the catalog offset and wraps the pool' do
      session = {}

      ShowcaseCursor.advance_index!(session, 3)

      assert_equal 1, ShowcaseCursor.index(session)

      ShowcaseCursor.advance_index!(session, 3)
      ShowcaseCursor.advance_index!(session, 3)

      assert_equal 0, ShowcaseCursor.index(session)
    end

    test 'retreats the catalog offset and wraps the pool' do
      session = { fiction_showcase_index: 0 }

      ShowcaseCursor.retreat_index!(session, 3)

      assert_equal 2, ShowcaseCursor.index(session)
    end

    test 'keeps genre offsets apart' do
      session = {}

      ShowcaseCursor.advance_genre!(session, 4, 3)
      ShowcaseCursor.advance_genre!(session, 9, 2)

      assert_equal 1, ShowcaseCursor.genre_index(session, 4)
      assert_equal 1, ShowcaseCursor.genre_index(session, 9)
    end
  end
end
