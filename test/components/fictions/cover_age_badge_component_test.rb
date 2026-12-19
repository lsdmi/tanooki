# frozen_string_literal: true

require 'test_helper'

module Fictions
  class CoverAgeBadgeComponentTest < ViewComponentTestCase
    setup { @fiction = fictions(:one) }

    test 'renders nothing for an unrated fiction' do
      @fiction.content_rating = :everyone
      render_inline(CoverAgeBadgeComponent.new(fiction: @fiction))

      assert_no_selector 'span'
    end

    test '16+ is a top-hanging amber text ribbon' do
      @fiction.content_rating = :sixteen
      render_inline(CoverAgeBadgeComponent.new(fiction: @fiction))

      assert_selector 'span.top-0.right-3.from-amber-600\/80', text: '16+'
      assert_no_selector 'svg'
    end

    test '18+ is a top-hanging rose text ribbon' do
      @fiction.content_rating = :eighteen
      render_inline(CoverAgeBadgeComponent.new(fiction: @fiction))

      assert_selector 'span.top-0.right-3.from-rose-600\/80', text: '18+'
      assert_no_selector 'svg'
    end

    test 'the corner can be the left one' do
      render_inline(CoverAgeBadgeComponent.new(rating: 'sixteen', placement: :corner_left))

      assert_selector 'span.absolute.left-3.top-0', text: '16+'
      assert_no_selector 'span.right-3'
    end

    test 'decorative marks are hidden from assistive tech' do
      @fiction.content_rating = :eighteen
      render_inline(CoverAgeBadgeComponent.new(fiction: @fiction, decorative: true))

      assert_selector 'span[aria-hidden="true"]', text: '18+'
      assert_no_selector 'span[role="img"]'
    end

    test 'small size uses the compact ribbon padding' do
      @fiction.content_rating = :sixteen
      render_inline(CoverAgeBadgeComponent.new(fiction: @fiction, size: :sm))

      assert_selector 'span.right-2.text-\[11px\]', text: '16+'
    end
  end
end
