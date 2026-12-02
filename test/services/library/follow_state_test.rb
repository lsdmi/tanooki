# frozen_string_literal: true

require 'test_helper'

module Library
  class FollowStateTest < ActiveSupport::TestCase
    include NotificationReadersHelper

    setup do
      @reader = create_reader('followstate')
      @reading = ReadingProgress.create!(user: @reader, fiction: fictions(:one), chapter: chapters(:one),
                                         status: :active)
    end

    test 'a reading with unread chapters has an update' do
      create_notification(@reader, chapters(:two))

      assert_equal 1, state.update_for(@reading).count
    end

    test 'a reading with nothing new has no update' do
      assert_nil state.update_for(@reading)
    end

    test 'the mute of the reader is found by fiction' do
      mute = NotificationMute.create!(user: @reader, fiction: @reading.fiction)

      assert_equal mute, state.mute_for(@reading)
    end

    private

    def state = FollowState.new(@reader, [@reading])
  end
end
