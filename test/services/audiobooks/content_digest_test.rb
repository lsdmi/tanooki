# frozen_string_literal: true

require 'test_helper'

module Audiobooks
  class ContentDigestTest < ActiveSupport::TestCase
    test 'the same narration text keeps the same digest' do
      text = "Розділ перший.\n\nТой самий текст."

      assert_equal ContentDigest.call(text), ContentDigest.call(text)
      assert_not_equal ContentDigest.call(text), ContentDigest.call("#{text}!")
    end
  end
end
