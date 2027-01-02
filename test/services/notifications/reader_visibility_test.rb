# frozen_string_literal: true

require 'test_helper'

module Notifications
  class ReaderVisibilityTest < ActiveSupport::TestCase
    include NotificationReadersHelper

    test 'an 18+ fiction is hidden from a reader who has not acknowledged the age gate' do
      reader = create_reader('a')

      assert_empty ReaderVisibility.call(user_ids: [reader.id], fiction: fictions(:eighteen))
    end

    test 'an 18+ fiction is visible to a reader who acknowledged the age gate' do
      reader = create_reader('a')
      reader.update_column(:adult_content_acknowledged_at, Date.current)

      visible = ReaderVisibility.call(user_ids: [reader.id], fiction: fictions(:eighteen))

      assert_equal [reader.id], visible
    end

    test 'a rating cap of 16 hides 18+ but keeps 16+ and everyone-rated fictions' do
      reader = users(:user_one)
      reader.update_column(:adult_content_acknowledged_at, Date.current)
      ids = [reader.id]

      assert_empty ReaderVisibility.call(user_ids: ids, fiction: fictions(:eighteen))
      assert_equal ids, ReaderVisibility.call(user_ids: ids, fiction: fictions(:two))
      assert_equal ids, ReaderVisibility.call(user_ids: ids, fiction: fictions(:one))
    end

    test 'a hidden genre hides the fiction for that reader only' do
      hidden_for = users(:user_two)
      other = create_reader('a')
      FictionGenre.create!(fiction: fictions(:two), genre: genres(:bl))

      visible = ReaderVisibility.call(user_ids: [hidden_for.id, other.id], fiction: fictions(:two))

      assert_equal [other.id], visible
    end

    test 'hiding AI translations still notifies the reader about an AI-only work' do
      reader = users(:user_two)
      reader.update!(hide_ai_translations: true)
      fiction_scanlators(:one).update!(ai_assist: 'assisted')

      assert_equal [reader.id], ReaderVisibility.call(user_ids: [reader.id], fiction: fictions(:one))
    end

    test 'readers without a filter row see everything' do
      reader = create_reader('a')

      assert_equal [reader.id], ReaderVisibility.call(user_ids: [reader.id], fiction: fictions(:two))
    end

    test 'readers who share a filter cost one lookup however many there are' do
      fiction = fictions(:two)
      one = [create_reader('a').id]
      many = %w[b c d e f].map { |label| create_reader(label).id }

      single_queries = sql_queries { ReaderVisibility.call(user_ids: one, fiction:) }
      batch_queries = sql_queries { ReaderVisibility.call(user_ids: many, fiction:) }

      assert_equal single_queries.size, batch_queries.size
    end

    private

    def sql_queries(&)
      queries = []
      callback = ->(*, payload) { queries << payload[:sql] unless payload[:name] == 'SCHEMA' }
      ActiveSupport::Notifications.subscribed(callback, 'sql.active_record', &)
      queries
    end
  end
end
