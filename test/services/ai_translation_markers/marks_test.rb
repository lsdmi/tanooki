# frozen_string_literal: true

require 'test_helper'

module AiTranslationMarkers
  class MarksTest < ActiveSupport::TestCase
    test 'assisted pair is marked' do
      fiction_scanlators(:one).update!(ai_assist: 'assisted')

      assert Marks.marked?(fictions(:one).id, scanlators(:one).id)
      assert Marks.any_marked?(fictions(:one).id)
    end

    test 'none and unspecified are not marked' do
      pair = fiction_scanlators(:one)

      assert_not Marks.marked?(pair.fiction_id, pair.scanlator_id)

      pair.update!(ai_assist: 'none')

      assert_not Marks.marked?(pair.fiction_id, pair.scanlator_id)
    end

    test 'an original is never marked even if the row says assisted' do
      fiction = fictions(:one)
      FictionGenre.create!(fiction:, genre: genres(:original))
      fiction_scanlators(:one).update_columns(ai_assist: 'assisted')

      assert_not Marks.marked?(fiction.id, scanlators(:one).id)
    end
  end
end
