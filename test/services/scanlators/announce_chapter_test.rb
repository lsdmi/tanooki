# frozen_string_literal: true

require 'test_helper'

module Scanlators
  class AnnounceChapterTest < ActiveSupport::TestCase
    include TelegramBotHelper

    setup do
      @chapter = chapters(:one)
      @scanlator = scanlators(:one)
      @scanlator.update_columns(telegram_id: 'team_channel', telegram_ready_at: Time.current)
      ScanlatorChapterPost.delete_all
      ENV['TELEGRAM_KEY'] = 'test-key'
    end

    teardown do
      ENV.delete('TELEGRAM_KEY')
    end

    test 'posts once to the team telegram and stamps the pair' do
      sent = []
      stub_sender(sent) { AnnounceChapter.call(@chapter) }

      assert_equal({ chat_id: '@team_channel', disable_preview: true }, sent.sole.slice(:chat_id, :disable_preview))
      assert_match %r{📖 <a href="https://baka\.in\.ua/fictions/}, sent.sole[:text]
      assert_not_includes sent.sole[:text], '<blockquote>'
    end

    test 'read link is an inline button, not a text url' do
      sent = []
      stub_sender(sent) { AnnounceChapter.call(@chapter) }
      button = sent.sole[:reply_markup].inline_keyboard.sole.sole

      assert_equal 'Читати', button.text
      assert_match %r{\Ahttps://baka\.in\.ua/chapters/}, button.url
    end

    test 'support button sits under read when the team has a jar' do
      @scanlator.update_column(:bank_url, 'https://send.monobank.ua/jar/abc')
      sent = []
      stub_sender(sent) { AnnounceChapter.call(@chapter) }
      rows = sent.sole[:reply_markup].inline_keyboard

      assert_equal([%w[Читати], %w[Підтримати]], rows.map { |row| row.map(&:text) })
      assert_equal 'https://send.monobank.ua/jar/abc', rows.last.sole.url
    end

    test 'stamps the chapter after posting' do
      stub_sender([]) { AnnounceChapter.call(@chapter) }

      assert ScanlatorChapterPost.exists?(scanlator: @scanlator, chapter: @chapter)
    end

    test 'jar stays on the support button, not in the thank-you quote' do
      @scanlator.update_column(:bank_url, 'https://send.monobank.ua/jar/abc')
      sent = []
      stub_sender(sent) { AnnounceChapter.call(@chapter) }

      assert_includes sent.sole[:text], '<b>💛 Дякуємо, що читаєте з нами!</b>'
      assert_not_includes sent.sole[:text], 'send.monobank.ua'
    end

    test 'a second announce does not post again' do
      sent = []
      stub_sender(sent) { AnnounceChapter.call(@chapter) }
      stub_sender(sent) { AnnounceChapter.call(@chapter) }

      assert_equal 1, sent.size
    end

    test 'skips a draft and a future schedule' do
      sent = []
      @chapter.update_column(:status, 'draft')
      stub_sender(sent) { AnnounceChapter.call(@chapter) }

      assert_empty sent

      @chapter.update_columns(status: 'published', published_at: 1.hour.from_now)
      stub_sender(sent) { AnnounceChapter.call(@chapter.reload) }

      assert_empty sent
    end

    test 'does not post when the bot is not ready' do
      @scanlator.update_column(:telegram_ready_at, nil)
      sent = []
      stub_sender(sent) { AnnounceChapter.call(@chapter) }

      assert_empty sent
      assert_not ScanlatorChapterPost.exists?(scanlator: @scanlator, chapter: @chapter)
    end

    test 'a channel the bot cannot reach disconnects the team and skips the catalogue' do
      error = telegram_error(403, description: 'Forbidden: bot is not a member of the channel chat')

      TelegramDigests::Sender.stub(:call, ->(*) { raise error }) do
        AnnounceChapter.call(@chapter)
      end

      assert_nil @scanlator.reload.telegram_ready_at
      assert ScanlatorChapterPost.exists?(scanlator: @scanlator, chapter: @chapter)
    end

    test 'an invite hash is not posted' do
      @scanlator.update_columns(telegram_id: '+pJ53S0W8CHhhNzdi', telegram_ready_at: Time.current)
      sent = []
      stub_sender(sent) { AnnounceChapter.call(@chapter) }

      assert_empty sent
    end

    test 'does not post without a telegram id or without TELEGRAM_KEY' do
      sent = []
      @scanlator.update_column(:telegram_id, nil)
      stub_sender(sent) { AnnounceChapter.call(@chapter) }

      assert_empty sent

      ScanlatorChapterPost.delete_all
      @scanlator.update_columns(telegram_id: 'team_channel', telegram_ready_at: Time.current)
      ENV.delete('TELEGRAM_KEY')
      stub_sender(sent) { AnnounceChapter.call(@chapter) }

      assert_empty sent
    end

    private

    def stub_sender(sent, &)
      TelegramDigests::Sender.stub(:call, lambda { |text, chat_id:, disable_preview: false, reply_markup: nil|
        sent << { text:, chat_id:, disable_preview:, reply_markup: }
      }, &)
    end
  end
end
