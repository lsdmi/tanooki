# frozen_string_literal: true

require 'test_helper'

module Root
  class RecentlyUpdatedHelperTest < ActionView::TestCase
    include RecentlyUpdatedHelper

    test 'recently_updated_cards skip fictions without a latest chapter' do
      fiction = fictions(:one)
      chapter = chapters(:one)

      cards = recently_updated_cards([fiction], { fiction.id => chapter })
      skipped = recently_updated_cards([fiction], {})

      assert_equal [{ fiction:, chapter: }], cards
      assert_empty skipped
    end
  end
end
