# frozen_string_literal: true

require 'test_helper'

module AiTranslationMarkers
  class DeclareTest < ActiveSupport::TestCase
    setup do
      @fiction = fictions(:one)
      @own_team = scanlators(:two)
      @foreign_team = scanlators(:one)
      @pair = FictionScanlator.create!(fiction: @fiction, scanlator: @own_team)
    end

    test 'a team member writes their own pair' do
      result = Declare.call(user: users(:user_two), fiction: @fiction, scanlator: @own_team, ai_assist: 'assisted')

      assert_predicate result, :success?
      assert_equal 'assisted', @pair.reload.ai_assist
    end

    test 'a team member cannot write another team pair' do
      result = Declare.call(user: users(:user_two), fiction: @fiction, scanlator: @foreign_team, ai_assist: 'none')

      assert_not result.success?
      assert_equal I18n.t('ai_translation_markers.errors.forbidden'), result.error
      assert_nil fiction_scanlators(:one).reload.ai_assist
    end

    test 'an admin writes any pair' do
      result = Declare.call(user: users(:user_one), fiction: @fiction, scanlator: @own_team, ai_assist: 'none')

      assert_predicate result, :success?
      assert_equal 'none', @pair.reload.ai_assist
    end

    test 'an original refuses assisted' do
      FictionGenre.create!(fiction: @fiction, genre: genres(:original))

      result = Declare.call(user: users(:user_one), fiction: @fiction, scanlator: @own_team, ai_assist: 'assisted')

      assert_not result.success?
      assert_equal I18n.t('ai_translation_markers.errors.original'), result.error
      assert_nil @pair.reload.ai_assist
    end
  end
end
