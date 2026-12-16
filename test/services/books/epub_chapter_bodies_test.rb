# frozen_string_literal: true

require 'test_helper'

module Books
  class EpubChapterBodiesTest < ActiveSupport::TestCase
    test 'reads stored fragment without Action Text view annotations' do
      chapter = chapters(:one)
      html = EpubChapterBodies.raw_html(chapter)

      assert_no_match(/<!--\s*BEGIN/, html)
      assert_predicate html, :present?
    end
  end
end
