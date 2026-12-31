# frozen_string_literal: true

require 'test_helper'

module Chapters
  class PersistAiAssistTest < ActiveSupport::TestCase
    setup do
      @user = users(:user_two)
      @fiction = fictions(:one)
      @pair = FictionScanlator.create!(fiction: @fiction, scanlator: scanlators(:two))
    end

    test 'first publish of a new pair succeeds without an answer' do
      chapter = Chapter.new(user: @user)

      assert persist(chapter, intent: 'publish')
      assert_predicate chapter, :published?
      assert_nil @pair.reload.ai_assist
    end

    test 'a draft of a new pair can be saved without an answer' do
      chapter = Chapter.new(user: @user)

      assert persist(chapter, intent: 'draft')
      assert_predicate chapter, :draft?
      assert_nil @pair.reload.ai_assist
    end

    private

    def persist(chapter, intent:)
      Persist.call(chapter:, attributes: persist_attrs, intent:, user: @user)
    end

    def persist_attrs
      {
        content: 'x' * 500,
        fiction_id: @fiction.id,
        number: 91,
        scanlator_ids: [scanlators(:two).id.to_s],
        title: 'AI assist chapter'
      }
    end
  end
end
