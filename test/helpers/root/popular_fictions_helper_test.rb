# frozen_string_literal: true

require 'test_helper'

module Root
  class PopularFictionsHelperTest < ActionView::TestCase
    include PopularFictionsHelper
    include Fictions::FormattingHelper

    test 'popular_fiction_card_stats carries only views and rating, never genres' do
      fiction = fictions(:one)
      fiction.genres = [genres(:three), genres(:one), genres(:two)]

      stats = popular_fiction_card_stats(fiction)

      assert_equal %i[rating views], stats.keys.sort
    end
  end
end
