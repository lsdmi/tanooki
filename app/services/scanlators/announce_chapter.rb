# frozen_string_literal: true

require 'telegram/bot'

module Scanlators
  # Posts one live chapter to each team's Telegram channel. Idempotent via scanlator_chapter_posts.
  # A Telegram error is raised so the job/detector can retry; the site release is already saved.
  class AnnounceChapter
    def self.call(chapter)
      new(chapter).call
    end

    def initialize(chapter)
      @chapter = chapter
    end

    def call
      return unless Chapter.released.exists?(chapter.id)
      return if chapter.fiction.nil?
      return if chapter.license_hidden?

      chapter.scanlators.find_each { |scanlator| announce(scanlator) }
    end

    private

    attr_reader :chapter

    def announce(scanlator)
      return if ScanlatorChapterPost.exists?(scanlator_id: scanlator.id, chapter_id: chapter.id)

      post(scanlator) if postable?(scanlator)
      stamp(scanlator)
    end

    def postable?(scanlator)
      scanlator.telegram_id.present? && ENV['TELEGRAM_KEY'].present?
    end

    def post(scanlator)
      TelegramDigests::Sender.call(
        message,
        chat_id: "@#{scanlator.telegram_id.delete_prefix('@')}",
        disable_preview: true,
        reply_markup: keyboard(scanlator)
      )
    end

    def stamp(scanlator)
      ScanlatorChapterPost.create!(scanlator:, chapter:, posted_at: Time.current)
    rescue ActiveRecord::RecordNotUnique, ActiveRecord::RecordInvalid
      # Another worker stamped the same pair.
    end

    def message
      fiction = ERB::Util.html_escape(chapter.fiction.title)
      heading = ERB::Util.html_escape(chapter.display_title)
      title = %(<a href="#{fiction_url}"><b>#{fiction}</b></a>)
      body = %(📖 #{title} — #{heading})

      [body, '', I18n.t('scanlators.telegram_post.footer')].join("\n")
    end

    def keyboard(scanlator)
      buttons = [url_button('scanlators.telegram_post.button', chapter_url)]
      buttons << url_button('scanlators.telegram_post.support_button', scanlator.donation_url) if scanlator.donation_url
      Telegram::Bot::Types::InlineKeyboardMarkup.new(inline_keyboard: buttons.zip)
    end

    def url_button(label_key, url)
      Telegram::Bot::Types::InlineKeyboardButton.new(text: I18n.t(label_key), url:)
    end

    def chapter_url
      Rails.application.routes.url_helpers.chapter_url(chapter, host: host, protocol: 'https')
    end

    def fiction_url
      Rails.application.routes.url_helpers.fiction_url(chapter.fiction, host: host, protocol: 'https')
    end

    def host
      URI.parse(ApplicationHelper::PRODUCTION_URL).host
    end
  end
end
