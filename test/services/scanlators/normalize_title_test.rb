# frozen_string_literal: true

require 'test_helper'

module Scanlators
  class NormalizeTitleTest < ActiveSupport::TestCase
    test 'keeps letters and digits and drops punctuation and case' do
      assert_equal 'тисячаосеней', NormalizeTitle.call('  Тисяча осеней! ')
      assert_equal 'fateua', NormalizeTitle.call('Fate-UA')
      assert_equal '', NormalizeTitle.call('— …')
    end
  end
end
