# frozen_string_literal: true

require 'test_helper'

module AiTranslationMarkers
  class TocVisibilityTest < ActiveSupport::TestCase
    setup do
      @fiction = fictions(:one)
      @chapter = chapters(:one)
      fiction_scanlators(:one).update!(ai_assist: 'assisted')
    end

    test 'hides a chapter whose only team is assisted' do
      other = scanlators(:two)
      FictionScanlator.create!(fiction: @fiction, scanlator: other)
      kept = Chapter.create!(
        fiction: @fiction, user: users(:user_two), title: 'Other', number: 3, content: 'x' * 500,
        scanlator_ids: [other.id]
      )
      listed = TocVisibility.new(@fiction, hide: true).listed([@chapter, kept])

      assert_equal [kept], listed
    end

    test 'keeps a mixed chapter that still has an unmarked team' do
      other = scanlators(:two)
      FictionScanlator.create!(fiction: @fiction, scanlator: other)
      ChapterScanlator.create!(chapter: @chapter, scanlator: other)

      listed = TocVisibility.new(@fiction, hide: true).listed([@chapter])

      assert_equal [@chapter], listed
    end

    test 'the flag off keeps every chapter' do
      listed = TocVisibility.new(@fiction, hide: false).listed([@chapter])

      assert_equal [@chapter], listed
    end
  end
end
