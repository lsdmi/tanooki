# frozen_string_literal: true

require 'test_helper'

module Scanlators
  class DetectChapterPostsJobTest < ActiveJob::TestCase
    include TelegramBotHelper

    setup do
      @chapter = chapters(:one)
      scanlators(:one).update_columns(telegram_id: 'team_channel', telegram_ready_at: Time.current)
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
      TelegramReady.stub(:refresh_waiting, nil) do
        TelegramDigests::Sender.stub(:call, ->(_text, chat_id:, **) { sent << chat_id }) do
          DetectChapterPostsJob.perform_now
          DetectChapterPostsJob.perform_now
        end
      end

      assert_equal ['@team_channel'], sent
    end

    test 'a scheduled chapter is announced when its time comes, not before' do
      @chapter.update_columns(status: 'published', published_at: 1.hour.from_now)
      sent = []
      TelegramReady.stub(:refresh_waiting, nil) do
        TelegramDigests::Sender.stub(:call, ->(_text, chat_id:, **) { sent << chat_id }) do
          DetectChapterPostsJob.perform_now

          assert_empty sent

          travel 2.hours do
            DetectChapterPostsJob.perform_now
          end
        end
      end

      assert_equal ['@team_channel'], sent
    end

    test 'a team that is not ready is not announced' do
      scanlators(:one).update_column(:telegram_ready_at, nil)
      sent = []
      TelegramReady.stub(:refresh_waiting, nil) do
        TelegramDigests::Sender.stub(:call, ->(_text, chat_id:, **) { sent << chat_id }) do
          DetectChapterPostsJob.perform_now
        end
      end

      assert_empty sent
    end

    test 'an invite hash is skipped instead of failing the run' do
      scanlators(:one).update_columns(telegram_id: '+pJ53S0W8CHhhNzdi', telegram_ready_at: Time.current)
      sent = []
      TelegramReady.stub(:refresh_waiting, nil) do
        TelegramDigests::Sender.stub(:call, ->(_text, chat_id:, **) { sent << chat_id }) do
          DetectChapterPostsJob.perform_now
        end
      end

      assert_empty sent
    end

    test 'a transient Telegram error still fails the run' do
      TelegramReady.stub(:refresh_waiting, nil) do
        TelegramDigests::Sender.stub(:call, ->(*) { raise 'execution expired' }) do
          assert_raises(ApplicationJob::BatchErrors) { DetectChapterPostsJob.perform_now }
        end
      end
    end

    test 'a Telegram timeout while checking waiting teams does not fail the run' do
      scanlators(:one).update_column(:telegram_ready_at, nil)
      ScanlatorChapterPost.delete_all
      api = Object.new
      api.define_singleton_method(:get_me) { Struct.new(:id).new(42) }
      api.define_singleton_method(:get_chat_member) { |**| raise Faraday::ConnectionFailed, 'Net::OpenTimeout' }

      TelegramBot.stub(:client, Struct.new(:api).new(api)) do
        assert_nothing_raised { DetectChapterPostsJob.perform_now }
      end
    end
  end
end
