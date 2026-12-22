# frozen_string_literal: true

require 'test_helper'

module Scanlators
  class DetectChapterPostsJobTest < ActiveJob::TestCase
    setup do
      @chapter = chapters(:one)
      scanlators(:one).update_column(:telegram_id, 'team_channel')
      ScanlatorChapterPost.delete_all
      stamp_other_chapters
      ENV['TELEGRAM_KEY'] = 'test-key'
    end

    teardown do
      ENV.delete('TELEGRAM_KEY')
    end

    def stamp_other_chapters
      now = Time.current
      Chapter.where.not(id: @chapter.id).includes(:scanlators).find_each do |chapter|
        chapter.scanlators.each do |scanlator|
          ScanlatorChapterPost.create!(scanlator:, chapter:, posted_at: now)
        end
      end
    end

    test 'announces a live chapter once' do
      sent = []
      TelegramDigests::Sender.stub(:call, ->(_text, chat_id:, **) { sent << chat_id }) do
        DetectChapterPostsJob.perform_now
        DetectChapterPostsJob.perform_now
      end

      assert_equal ['@team_channel'], sent
    end

    test 'a scheduled chapter is announced when its time comes, not before' do
      @chapter.update_columns(status: 'published', published_at: 1.hour.from_now)
      sent = []
      TelegramDigests::Sender.stub(:call, ->(_text, chat_id:, **) { sent << chat_id }) do
        DetectChapterPostsJob.perform_now

        assert_empty sent

        travel 2.hours do
          DetectChapterPostsJob.perform_now
        end
      end

      assert_equal ['@team_channel'], sent
    end
  end
end
