# frozen_string_literal: true

require 'test_helper'

module Scanlators
  class StampExistingReleasesTest < ActiveSupport::TestCase
    test 'connecting telegram stamps already released chapters and does not post them' do
      scanlator = scanlators(:one)
      scanlator.update_column(:telegram_id, nil)
      ScanlatorChapterPost.delete_all
      ENV['TELEGRAM_KEY'] = 'test-key'
      sent = []

      TelegramReady.stub(:call, nil) do
        TelegramDigests::Sender.stub(:call, ->(*) { sent << true }) do
          scanlator.update!(telegram_id: 'team_channel')
          DetectChapterPostsJob.perform_now
        end
      end

      assert_empty sent
      assert ScanlatorChapterPost.exists?(scanlator:, chapter: chapters(:one))
    ensure
      ENV.delete('TELEGRAM_KEY')
    end
  end
end
