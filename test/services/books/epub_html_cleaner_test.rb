# frozen_string_literal: true

require 'test_helper'

module Books
  class EpubHtmlCleanerTest < ActiveSupport::TestCase
    test 'strips Action Text filename annotation comments' do
      html = <<~HTML
        <!-- BEGIN app/views/layouts/action_text/contents/_content.html.erb
        --><p>Hi</p><!-- END app/views/layouts/action_text/contents/_content.html.erb -->
      HTML

      cleaned = EpubHtmlCleaner.call(html)

      assert_includes cleaned, '<p>Hi</p>'
      assert_no_match(/<!--/, cleaned)
      assert_no_match(/BEGIN|END/, cleaned)
    end

    test 'leaves content without comments unchanged' do
      html = '<p>Only text</p>'

      assert_equal html, EpubHtmlCleaner.call(html)
    end

    test 'strips obsolete presentational attributes' do
      html = '<p class="MsoNormal" style="text-align: center" align="center"><span>***</span></p>'

      cleaned = EpubHtmlCleaner.call(html)

      assert_includes cleaned, 'style="text-align: center"'
      assert_no_match(/\salign=/, cleaned)
    end
  end
end
