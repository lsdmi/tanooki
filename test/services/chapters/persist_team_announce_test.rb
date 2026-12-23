# frozen_string_literal: true

require 'test_helper'

module Chapters
  class PersistTeamAnnounceTest < ActiveSupport::TestCase
    setup do
      @user = users(:user_one)
      @fiction = fictions(:one)
      @chapter = Chapter.new(user: @user)
      scanlators(:one).update_columns(telegram_id: 'team_channel', telegram_ready_at: Time.current)
    end

    test 'publishing now queues an immediate team announce' do
      before = Time.current
      assert_difference -> { announce_jobs.count } do
        publish(published_at: nil)
      end
      assert_in_delta before, announce_jobs.last.scheduled_at, 5.seconds
    end

    test 'a scheduled chapter queues the announce for its release time' do
      scheduled = 2.days.from_now.change(usec: 0)

      publish(published_at: scheduled)

      assert_in_delta scheduled, announce_jobs.last.scheduled_at, 1.second
      assert_equal [@chapter.id], announce_jobs.last.arguments['arguments']
    end

    test 'does not queue an announce when the bot is not ready' do
      scanlators(:one).update_column(:telegram_ready_at, nil)

      assert_no_difference -> { announce_jobs.count } do
        publish(published_at: nil)
      end
    end

    test 'saving a draft queues no announce' do
      assert_no_difference -> { announce_jobs.count } do
        Persist.call(
          chapter: @chapter,
          attributes: persist_attrs(content: 'short'),
          intent: 'draft',
          user: @user
        )
      end
    end

    private

    def publish(published_at:)
      Persist.call(
        chapter: @chapter,
        attributes: persist_attrs(published_at:),
        intent: 'publish',
        user: @user
      )
    end

    def persist_attrs(**overrides)
      {
        content: 'x' * 500,
        fiction_id: @fiction.id,
        number: 88,
        scanlator_ids: [scanlators(:one).id.to_s],
        title: 'Persist chapter'
      }.merge(overrides)
    end

    def announce_jobs
      SolidQueue::Job.where(class_name: 'Scanlators::AnnounceChapterJob')
    end
  end
end
