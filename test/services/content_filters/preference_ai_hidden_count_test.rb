# frozen_string_literal: true

require 'test_helper'

module ContentFilters
  class PreferenceAiHiddenCountTest < ActiveSupport::TestCase
    test 'dropped_from counts an AI-only work together with a rating cap' do
      everyone = fictions(:one)
      sixteen = fictions(:two)
      eighteen = fictions(:eighteen)
      fiction_scanlators(:one).update!(ai_assist: 'assisted')
      preference = Preference.new(max_rating: 16, hide_ai_translations: true)
      pool = [everyone.id, sixteen.id, eighteen.id]
      visible = preference.apply(Fiction.where(id: pool)).pluck(:id)

      assert_equal [sixteen.id], visible
      assert_equal 2, preference.dropped_from(pool, visible)
    end
  end
end
