# frozen_string_literal: true

require 'test_helper'

module Studio
  class InboxTest < ActiveSupport::TestCase
    Item = Struct.new(:created_at)

    setup do
      @old_comment = Item.new(1.day.ago)
      @new_comment = Item.new(1.hour.ago)
      @report = Item.new(2.hours.ago)
    end

    test 'entries merge both sources newest first' do
      inbox = build(comments: [@old_comment, @new_comment], reports: [@report])

      assert_equal [@new_comment, @report, @old_comment], entry_records(inbox.entries('all'))
    end

    test 'the comments filter keeps only comments' do
      inbox = build(comments: [@new_comment], reports: [@report])

      assert_equal [@new_comment], entry_records(inbox.entries('comments'))
    end

    test 'the reports filter keeps only reports' do
      inbox = build(comments: [@new_comment], reports: [@report])

      assert_equal [@report], entry_records(inbox.entries('reports'))
    end

    test 'counts include reports only when the user may see them' do
      allowed = build(comments: [@new_comment], reports: [@report])
      denied = Inbox.new(comments: [@new_comment], report_groups: [], report_count: 0, reports_allowed: false)

      assert_equal({ all: 2, comments: 1, reviews: 0, reports: 1 }, allowed.counts)
      assert_equal({ all: 1, comments: 1, reviews: 0 }, denied.counts)
    end

    test 'the comments filter still counts reports it does not load' do
      inbox = Inbox.new(comments: [@new_comment], report_groups: [], report_count: 3, reports_allowed: true)

      assert_equal 3, inbox.counts[:reports]
    end

    test 'an unknown or forbidden filter falls back to all' do
      assert_equal 'all', Inbox.normalize_filter('bogus', reports_allowed: true)
      assert_equal 'all', Inbox.normalize_filter('reports', reports_allowed: false)
      assert_equal 'reports', Inbox.normalize_filter('reports', reports_allowed: true)
    end

    private

    def build(comments:, reports:)
      Inbox.new(comments:, report_groups: reports, report_count: reports.size, reports_allowed: true)
    end

    def entry_records(entries)
      entries.map(&:record)
    end
  end
end
