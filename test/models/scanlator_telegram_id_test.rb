# frozen_string_literal: true

require 'test_helper'

class ScanlatorTelegramIdTest < ActiveSupport::TestCase
  test 'strips a leading @ from the team telegram handle' do
    scanlator = scanlators(:one)
    scanlator.telegram_id = ' @Team_Channel '

    assert_equal 'Team_Channel', scanlator.telegram_id
    assert_predicate scanlator, :valid?
  end

  test 'a public username is a channel the bot can post to' do
    scanlator = scanlators(:one)
    scanlator.update_column(:telegram_id, 'Team_Channel')

    assert_equal 'Team_Channel', scanlator.telegram_username
    assert_includes Scanlator.with_telegram_channel, scanlator
  end

  test 'an invite hash is not a channel the bot can post to' do
    scanlator = scanlators(:one)
    scanlator.update_column(:telegram_id, '+pJ53S0W8CHhhNzdi')

    assert_nil scanlator.telegram_username
    assert_not_includes Scanlator.with_telegram_channel, scanlator
  end
end
