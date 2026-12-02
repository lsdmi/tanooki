# frozen_string_literal: true

require 'test_helper'

module Notifications
  class SubscribersTest < ActiveSupport::TestCase
    include NotificationReadersHelper

    setup do
      @fiction = fictions(:one)
      @chapter = chapters(:one)
    end

    test 'a reader with an active reading status subscribes' do
      reader = reader_of!(create_reader('a'))

      assert_includes subscriber_ids, reader.user_id
    end

    test 'finished, dropped and postponed readers do not subscribe' do
      finished = reader_of!(create_reader('a'), status: :finished)
      dropped = reader_of!(create_reader('b'), status: :dropped)
      postponed = reader_of!(create_reader('c'), status: :postponed)

      assert_empty subscriber_ids & [finished.user_id, dropped.user_id, postponed.user_id]
    end

    test 'a reader who muted the fiction is excluded' do
      muted = create_reader('a')
      reader_of!(muted)
      NotificationMute.create!(user: muted, fiction: @fiction)

      assert_not_includes subscriber_ids, muted.id
    end

    test 'a muted fiction does not affect other readers' do
      muted = create_reader('a')
      other = create_reader('b')
      reader_of!(muted)
      reader_of!(other)
      NotificationMute.create!(user: muted, fiction: @fiction)

      assert_includes subscriber_ids, other.id
    end

    test 'a reader with notifications switched off is excluded' do
      reader = create_reader('a')
      reader_of!(reader)
      reader.update_column(:notifications_enabled, false)

      assert_not_includes subscriber_ids, reader.id
    end

    test 'the chapter team is excluded' do
      member = create_reader('a')
      reader_of!(member)
      ScanlatorUser.create!(scanlator: scanlators(:one), user: member)

      assert_not_includes subscriber_ids, member.id
    end

    test 'the uploader is excluded even when not in the team' do
      uploader = create_reader('a')
      reader_of!(uploader)
      @chapter.update_column(:user_id, uploader.id)

      assert_not_includes subscriber_ids, uploader.id
    end

    private

    def subscriber_ids
      Subscribers.for(@chapter).pluck(:user_id)
    end

    def reader_of!(user, status: :active)
      ReadingProgress.create!(user:, fiction: @fiction, chapter: @chapter, status:)
    end
  end
end
