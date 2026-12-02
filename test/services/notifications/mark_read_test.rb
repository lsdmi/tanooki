# frozen_string_literal: true

require 'test_helper'

module Notifications
  class MarkReadTest < ActiveSupport::TestCase
    include NotificationReadersHelper

    setup do
      @reader = create_reader('reader')
      @other = create_reader('other')
      @one = create_notification(@reader, chapters(:one))
      @two = create_notification(@reader, chapters(:two))
      @elsewhere = create_notification(@reader, chapters(:three))
      @others = create_notification(@other, chapters(:one))
    end

    test 'a fiction is read as a whole' do
      MarkRead.fiction(@reader, fictions(:one).id)

      assert_not_nil @one.reload.read_at
      assert_not_nil @two.reload.read_at
    end

    test 'reading one fiction leaves the reader other fictions and other readers alone' do
      MarkRead.fiction(@reader, fictions(:one).id)

      assert_nil @elsewhere.reload.read_at
      assert_nil @others.reload.read_at
    end

    test 'an already read notification keeps its original read time' do
      earlier = 2.days.ago.change(usec: 0)
      @one.update!(read_at: earlier)

      MarkRead.fiction(@reader, fictions(:one).id)

      assert_equal earlier, @one.reload.read_at
    end

    test 'all reads every notification of the reader' do
      MarkRead.all(@reader)

      assert_not_nil @one.reload.read_at
      assert_not_nil @two.reload.read_at
      assert_not_nil @elsewhere.reload.read_at
    end

    test 'all leaves other readers alone' do
      MarkRead.all(@reader)

      assert_nil @others.reload.read_at
    end

    test 'it returns how many notifications it read' do
      assert_equal 2, MarkRead.fiction(@reader, fictions(:one).id)
      assert_equal 1, MarkRead.all(@reader)
      assert_equal 0, MarkRead.all(@reader)
    end
  end
end
