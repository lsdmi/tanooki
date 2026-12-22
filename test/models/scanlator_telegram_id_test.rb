# frozen_string_literal: true

require 'test_helper'

class ScanlatorTelegramIdTest < ActiveSupport::TestCase
  test 'strips a leading @ from the team telegram handle' do
    scanlator = scanlators(:one)
    scanlator.telegram_id = ' @Team_Channel '

    assert_equal 'Team_Channel', scanlator.telegram_id
    assert_predicate scanlator, :valid?
  end
end
