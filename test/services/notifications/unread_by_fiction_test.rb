# frozen_string_literal: true

require 'test_helper'

module Notifications
  class UnreadByFictionTest < ActiveSupport::TestCase
    include NotificationReadersHelper

    setup do
      @reader = create_reader('unreadone')
      @first = fictions(:one)
      @second = chapters(:three).fiction
    end

    test 'counts the unread chapters of each fiction' do
      create_notification(@reader, chapters(:one))
      create_notification(@reader, chapters(:two))
      create_notification(@reader, chapters(:three))

      entries = UnreadByFiction.new(@reader).for_fictions([@first.id, @second.id])

      assert_equal 2, entries.fetch(@first.id).count
      assert_equal 1, entries.fetch(@second.id).count
    end

    test 'the entry names the first unread chapter' do
      create_notification(@reader, chapters(:one))
      create_notification(@reader, chapters(:two))

      assert_equal 1, UnreadByFiction.new(@reader).for_fictions([@first.id]).fetch(@first.id).from_number
    end

    test 'the entry carries an unread notification of the fiction to read them by' do
      create_notification(@reader, chapters(:one))
      create_notification(@reader, chapters(:two))

      entry = UnreadByFiction.new(@reader).for_fictions([@first.id]).fetch(@first.id)

      assert_equal @first.id, Notification.find(entry.notification_id).fiction_id
    end

    test 'read notifications and other readers notifications are not counted' do
      create_notification(@reader, chapters(:one), read: true)
      create_notification(create_reader('unreadtwo'), chapters(:two))

      assert_empty UnreadByFiction.new(@reader).for_fictions([@first.id])
    end

    test 'only the asked fictions are returned' do
      create_notification(@reader, chapters(:one))
      create_notification(@reader, chapters(:three))

      assert_equal [@second.id], UnreadByFiction.new(@reader).for_fictions([@second.id]).keys
    end

    test 'a chapter that went back to draft is not counted' do
      create_notification(@reader, chapters(:one))
      chapters(:one).update_column(:status, 'draft')

      assert_empty UnreadByFiction.new(@reader).for_fictions([@first.id])
    end

    test 'no fictions, no query' do
      assert_equal({}, UnreadByFiction.new(@reader).for_fictions([]))
    end
  end
end
