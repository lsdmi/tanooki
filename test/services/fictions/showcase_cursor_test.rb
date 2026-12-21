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

    test 'jumps the catalog offset to a chosen slide' do
      session = { fiction_showcase_index: 0 }

      ShowcaseCursor.jump_index!(session, 2, 3)

      assert_equal 2, ShowcaseCursor.index(session)
    end

    test 'clamps a jump outside the pool' do
      session = {}

      ShowcaseCursor.jump_index!(session, 9, 3)

      assert_equal 2, ShowcaseCursor.index(session)
    end
  end
end
